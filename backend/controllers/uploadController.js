const { URL } = require('url');
const cloudinary = require('cloudinary').v2;

if (process.env.CLOUDINARY_URL) {
  try {
    const parsed = new URL(process.env.CLOUDINARY_URL);
    if (parsed.protocol === 'cloudinary:') {
      cloudinary.config({
        cloud_name: parsed.hostname,
        api_key: parsed.username,
        api_secret: parsed.password,
        secure: true,
      });
      console.log('Cloudinary configured for cloud:', parsed.hostname);
    } else {
      cloudinary.config({ cloudinary_url: process.env.CLOUDINARY_URL });
      console.log('Cloudinary configured from CLOUDINARY_URL.');
    }
  } catch (e) {
    console.warn('Failed to configure Cloudinary from CLOUDINARY_URL', e);
  }
}

function getCloudinaryUploadOptions() {
  const preset = (process.env.CLOUDINARY_UPLOAD_PRESET || '').trim();
  if (process.env.CLOUDINARY_URL) {
    return {};
  }
  return preset.length > 0 ? { upload_preset: preset } : {};
}

function uploadImage(req, res) {
  console.log('Upload request received', {
    userId: req.user?.sub || 'unknown',
    fileSize: req.file?.size ?? 0,
    preset: process.env.CLOUDINARY_UPLOAD_PRESET || 'unset',
    hasCloudinaryUrl: Boolean(process.env.CLOUDINARY_URL),
  });

  if (!req.file || !req.file.buffer) {
    console.warn('Upload request missing file or buffer.');
    return res.status(400).json({ message: 'No file provided.' });
  }

  const options = getCloudinaryUploadOptions();
  console.log('Cloudinary upload options:', options);

  const uploadStream = cloudinary.uploader.upload_stream(options, (error, result) => {
    if (error) {
      console.error('Cloudinary upload error:', error);
      return res.status(500).json({ message: 'Upload failed.', details: error });
    }

    if (!result?.secure_url) {
      console.error('Cloudinary upload completed without secure_url:', result);
      return res.status(500).json({ message: 'Upload failed.' });
    }

    return res.status(201).json({ secure_url: result.secure_url, raw: result });
  });

  uploadStream.end(req.file.buffer);
}

module.exports = { uploadImage, getCloudinaryUploadOptions };
