const path = require('path');
const dotenv = require('dotenv');
const mongoose = require('mongoose');

const usersData = require('./seedData/users');
const postsData = require('./seedData/posts');
const requestsData = require('./seedData/requests');
const conversationsData = require('./seedData/conversations');

const User = require('../models/user');
const Post = require('../models/post');
const Comment = require('../models/comment');
const Request = require('../models/request');
const Conversation = require('../models/conversation');
const Message = require('../models/message');

dotenv.config({ path: path.resolve(__dirname, '../.env') });

const LOCAL_URI_PATTERNS = ['localhost', '127.0.0.1', '::1'];

function isLocalMongoUri(uri) {
  if (!uri || typeof uri !== 'string') {
    return false;
  }

  if (uri.startsWith('mongodb+srv://')) {
    return false;
  }

  return LOCAL_URI_PATTERNS.some((pattern) => uri.includes(pattern));
}

async function clearCollections() {
  await Promise.all([
    User.deleteMany({}),
    Post.deleteMany({}),
    Comment.deleteMany({}),
    Request.deleteMany({}),
    Conversation.deleteMany({}),
    Message.deleteMany({})
  ]);
}

async function seed() {
  const uri = process.env.MONGO_URI || process.env.MONGODB_URI;

  if (!uri) {
    console.error('Error: MONGO_URI or MONGODB_URI is required in .env');
    process.exit(1);
  }

  if (!isLocalMongoUri(uri)) {
    console.error('Error: MongoDB URI does not appear to point to a local/dev database.');
    console.error('This seed script is intended for local development only.');
    process.exit(1);
  }

  try {
    await mongoose.connect(uri, { autoIndex: true });
    console.log('Connected to MongoDB');

    console.log('Clearing seeded collections...');
    await clearCollections();

    console.log('Seeding users...');
    const users = [];
    for (const userData of usersData) {
      const userPayload = { ...userData };
      delete userPayload.followingUsernames;
      const user = new User(userPayload);
      await user.save();
      users.push(user);
    }

    const userMap = users.reduce((acc, user) => {
      acc[user.username] = user;
      return acc;
    }, {});

    for (const userData of usersData) {
      const user = userMap[userData.username];
      if (!user || !Array.isArray(userData.followingUsernames)) {
        continue;
      }

      for (const followingUsername of userData.followingUsernames) {
        const followingUser = userMap[followingUsername];
        if (!followingUser) {
          continue;
        }

        if (!user.following.some((id) => String(id) === String(followingUser._id))) {
          user.following.push(followingUser._id);
        }

        if (!followingUser.followers.some((id) => String(id) === String(user._id))) {
          followingUser.followers.push(user._id);
        }
      }
    }

    await Promise.all(users.map((user) => user.save()));

    console.log('Seeding posts...');
    const posts = await Promise.all(
      postsData.map(async (postData) => {
        const author = userMap[postData.authorUsername];
        if (!author) {
          throw new Error(`Missing user for post author: ${postData.authorUsername}`);
        }

        const post = await Post.create({
          author: author._id,
          type: postData.type,
          title: postData.title,
          body: postData.body,
          images: postData.images,
          skills: postData.skills,
          category: postData.category,
          location: postData.location,
          likes: [],
          comments: [],
          shares: []
        });

        author.posts.push(post._id);
        return post;
      })
    );

    await Promise.all(
      Object.values(userMap).map((user) => user.save())
    );

    const postMap = posts.reduce((acc, post) => {
      acc[post.title] = post;
      return acc;
    }, {});

    console.log('Seeding comments...');
    const rootComments = [];

    postsData.forEach((postData) => {
      const post = postMap[postData.title];
      if (!post || !Array.isArray(postData.comments)) {
        return;
      }

      postData.comments.forEach((commentData) => {
        const author = userMap[commentData.authorUsername];
        if (!author) {
          throw new Error(`Missing user for comment author: ${commentData.authorUsername}`);
        }

        rootComments.push({
          key: commentData.key,
          author: author._id,
          post: post._id,
          parentComment: null,
          text: commentData.text,
          likes: [],
          replies: []
        });
      });
    });

    const createdRootComments = await Comment.insertMany(
      rootComments.map(({ key, ...comment }) => comment)
    );

    const commentMap = createdRootComments.reduce((acc, comment, index) => {
      acc[rootComments[index].key] = comment;
      return acc;
    }, {});

    const replyComments = [];
    postsData.forEach((postData) => {
      const post = postMap[postData.title];
      if (!post || !Array.isArray(postData.comments)) {
        return;
      }

      postData.comments.forEach((commentData) => {
        if (!Array.isArray(commentData.replies)) {
          return;
        }

        commentData.replies.forEach((replyData) => {
          const author = userMap[replyData.authorUsername];
          const parentComment = commentMap[replyData.parentKey];
          if (!author || !parentComment) {
            throw new Error(`Missing user or parent comment for reply: ${replyData.text}`);
          }

          replyComments.push({
            author: author._id,
            post: post._id,
            parentComment: parentComment._id,
            text: replyData.text,
            likes: [],
            replies: []
          });
        });
      });
    });

    const createdReplies = await Comment.insertMany(replyComments);
    await Promise.all(
      createdReplies.map((reply, index) => {
        return Comment.findByIdAndUpdate(replyComments[index].parentComment, {
          $push: { replies: reply._id }
        }).exec();
      })
    );

    console.log('Updating post comments arrays...');
    const commentIdsByPost = {};
    createdRootComments.concat(createdReplies).forEach((comment) => {
      const key = String(comment.post);
      commentIdsByPost[key] = commentIdsByPost[key] || [];
      commentIdsByPost[key].push(comment._id);
    });
    await Promise.all(
      posts.map((post) => {
        const commentIds = commentIdsByPost[String(post._id)] || [];
        post.comments = commentIds;
        return post.save();
      })
    );

    console.log('Seeding likes...');
    for (const postData of postsData) {
      const post = postMap[postData.title];
      if (!post || !Array.isArray(postData.likes)) {
        continue;
      }

      for (const username of postData.likes) {
        const user = userMap[username];
        if (!user) {
          throw new Error(`Missing user for like: ${username}`);
        }
        if (!post.likes.some((id) => String(id) === String(user._id))) {
          post.likes.push(user._id);
        }
      }
    }
    await Promise.all(posts.map((post) => post.save()));

    console.log('Seeding requests...');
    const requests = [];

    for (const requestData of requestsData) {
      const requester = userMap[requestData.requesterUsername];
      const recipient = userMap[requestData.recipientUsername];
      const post = postMap[requestData.postTitle];

      if (!requester || !recipient || !post) {
        throw new Error(`Missing request seed entity: ${JSON.stringify(requestData)}`);
      }

      const request = await Request.create({
        type: requestData.type,
        requester: requester._id,
        recipient: recipient._id,
        post: post._id,
        message: requestData.message,
        status: requestData.status,
        skill: requestData.skill
      });

      requester.requests.push(request._id);
      recipient.requests.push(request._id);
      requests.push(request);
    }

    await Promise.all(
      Object.values(userMap).map((user) => user.save())
    );

    console.log('Seeding conversations and messages...');
    const conversations = await Promise.all(
      conversationsData.map(async (conversationData) => {
        const participants = conversationData.participantUsernames.map((username) => {
          const user = userMap[username];
          if (!user) {
            throw new Error(`Missing conversation participant: ${username}`);
          }
          return user._id;
        });

        const conversation = await Conversation.create({
          participants,
          title: conversationData.title,
          unreadCount: conversationData.unreadCount,
          isGroup: false
        });

        const messages = await Promise.all(
          conversationData.messages.map(async (messageData) => {
            const sender = userMap[messageData.senderUsername];
            if (!sender) {
              throw new Error(`Missing message sender: ${messageData.senderUsername}`);
            }
            return Message.create({
              conversation: conversation._id,
              sender: sender._id,
              text: messageData.text,
              status: 'sent',
              isRead: messageData.isRead
            });
          })
        );

        const lastMessage = messages[messages.length - 1];
        conversation.lastMessage = lastMessage._id;
        await conversation.save();

        participants.forEach((participantId) => {
          const user = users.find((u) => String(u._id) === String(participantId));
          if (user && !user.conversations.includes(conversation._id)) {
            user.conversations.push(conversation._id);
          }
        });

        return conversation;
      })
    );

    await Promise.all(users.map((user) => user.save()));

    console.log('Seeding complete.');
    console.log('Seeded users: %d', users.length);
    console.log('Seeded posts: %d', posts.length);
    console.log('Seeded requests: %d', requests.length);
    console.log('Seeded conversations: %d', conversations.length);

    await mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('Seed error:', error);
    await mongoose.connection.close();
    process.exit(1);
  }
}

seed();
