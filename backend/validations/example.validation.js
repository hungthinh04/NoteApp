const Joi = require('joi');

const create = Joi.object({
  title: Joi.string().required().max(100).messages({
    'string.empty': 'Title không được để trống',
    'string.max': 'Title không được vượt quá 100 ký tự',
    'any.required': 'Title là bắt buộc'
  }),
  description: Joi.string().max(500).allow('', null).messages({
    'string.max': 'Description không được vượt quá 500 ký tự'
  }),
  isActive: Joi.boolean().default(true)
});

const update = Joi.object({
  title: Joi.string().max(100).messages({
    'string.max': 'Title không được vượt quá 100 ký tự'
  }),
  description: Joi.string().max(500).allow('', null).messages({
    'string.max': 'Description không được vượt quá 500 ký tự'
  }),
  isActive: Joi.boolean()
}).min(1).messages({
  'object.min': 'Cần ít nhất một trường để cập nhật'
});

module.exports = {
  create,
  update
};

