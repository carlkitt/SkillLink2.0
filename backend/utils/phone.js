function normalizePhone(phone) {
  const trimmed = (phone || '').toString().trim();
  if (!trimmed) {
    return null;
  }

  if (/^09\d{9}$/.test(trimmed)) {
    return `+63${trimmed.slice(1)}`;
  }

  if (/^\+639\d{9}$/.test(trimmed)) {
    return trimmed;
  }

  return null;
}

function validatePhilippinePhone(phone) {
  return normalizePhone(phone) !== null;
}

module.exports = {
  normalizePhone,
  validatePhilippinePhone,
};
