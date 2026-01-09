class ProductValidator < ActiveModel::Validator
    def validate(record)
        self.validate_stock(record)
    end

    def validate_stock(record)
        if record.stock < 3
            record.errors.add(:stock, 'El stock no puede ser un valor negativo')
        end
    end
end