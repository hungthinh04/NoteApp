const Joi = require('joi');

const create = Joi.object({
  title: Joi.string().max(200).allow('', null),
  content: Joi.string().allow('', null),
  tags: Joi.array().items(Joi.string()),
});

const update = Joi.object({
  title: Joi.string().max(200).allow('', null),
  content: Joi.string().allow('', null),
  tags: Joi.array().items(Joi.string()),
});

module.exports = {
  create,
  update,
};

