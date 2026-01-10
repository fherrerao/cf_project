# == Schema Information
#
# Table name: products
#
#  id         :bigint           not null, primary key
#  title      :string
#  code       :string
#  price      :integer          default(0)
#  stock      :integer          default(0)
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Product < ApplicationRecord
    has_many :shopping_cart_products

    before_save :validate_product
    after_save :send_notification
    after_save :push_notification, if: :discount?

    before_update :code_notification_changed, if: :code_changed?
    after_update :low_stock_notification, if: :low_stock?

    validates :title, presence: { message: 'Es necesario definir un valor para el título' }
    validates :code, presence: { message: 'Es necesario definir un valor para el código' }
    
    validates :code, uniqueness: { message: 'El código: %{value} ya se encuentra en uso'  }

    validates :price, length: { in: 3..10, message: 'La longitud del precio debe ser entre 3 y 10 caracteres' }, if: :has_price?

    validate :code_validate

    validates_with ProductValidator

    scope :available, -> (min=1) { where('stock >= ?', min)}
    scope :order_price_desc, -> { order('price DESC') }

    scope :available_and_order_price_desc, -> (min=1) { available(min).order_price_desc }

    def discount?
        self.total < 5
    end

    def total
        self.price / 100
    end

    def has_price?
        !self.price.nil? && self.price > 0
    end

    def self.top_5_available
        self.available(30).limit(5).order_price_desc.select(:title, :code)
    end

    private

    def code_validate
        if self.code.nil? || self.code.length < 3
            self.errors.add(:code, 'El cpdigo debe poseer al menos 3 caracteres')
        end
    end

    def validate_product
        puts "\n\n\n>>> Un nuevo producto será añadido a almacenamiento"
    end

    def push_notification
        puts "\n\n\n>>>  Un nuevo producto está en descuento: #{self.title}"
    end

    def send_notification
        puts "\n\n\n>>> Un nuevo producto fue añadido a almacén: #{self.title} - $#{self.total} USD"
    end

    def code_notification_changed
        puts "\n\n\n\>>>> El codigo fue modificado"
    end

    def low_stock_notification
      puts "\n\n\n\>>>> El stock de #{self.title} esta bajo en almacen con #{self.stock} unidades."
    end

    def low_stock?
      self.saved_change_to_stock? && self.stock <= 5      
    end

end
