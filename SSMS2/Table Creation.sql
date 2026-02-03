-- Create Agent table with auto-increment
CREATE TABLE Agent (
    agent_id INT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(100) NOT NULL,
    phone_no VARCHAR(20),
    location VARCHAR(100)
);

-- Create Shop table with auto-increment
CREATE TABLE Shop (
    shop_id INT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(100) NOT NULL,
    address VARCHAR(200),
    phone_number VARCHAR(20)
);

-- Create Supplier table with auto-increment
CREATE TABLE Supplier (
    supplier_id INT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    address VARCHAR(200)
);

-- Create Sales_Rep table with auto-increment
CREATE TABLE Sales_Rep (
    sales_rep_id INT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(100) NOT NULL,
    territory VARCHAR(100),
    phone_number VARCHAR(20)
);

-- Create Product table with FK to Supplier with auto-increment
CREATE TABLE Product (
    product_id INT PRIMARY KEY IDENTITY(1,1),
    supplier_id INT,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    price DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Product_Supplier FOREIGN KEY (supplier_id)
        REFERENCES Supplier(supplier_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Create Payment table with auto-increment
CREATE TABLE Payment (
    payment_id INT PRIMARY KEY IDENTITY(1,1),
    payment_date DATE,
    method VARCHAR(50),
    amount DECIMAL(10,2) NOT NULL
);

-- Create Order table with multiple FKs with auto-increment
CREATE TABLE [Order] (
    order_id INT PRIMARY KEY IDENTITY(1,1),
    agent_id INT,
    shop_id INT,
    sales_rep_id INT,
    payment_id INT,
    status VARCHAR(50),
    CONSTRAINT FK_Order_Agent FOREIGN KEY (agent_id)
        REFERENCES Agent(agent_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT FK_Order_Shop FOREIGN KEY (shop_id)
        REFERENCES Shop(shop_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT FK_Order_SalesRep FOREIGN KEY (sales_rep_id)
        REFERENCES Sales_Rep(sales_rep_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT FK_Order_Payment FOREIGN KEY (payment_id)
        REFERENCES Payment(payment_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Create Inventory table with FKs with auto-increment
CREATE TABLE Inventory (
    inventory_id INT PRIMARY KEY IDENTITY(1,1),
    product_id INT,
    agent_id INT,
    quantity INT NOT NULL,
    last_update_date DATE,
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (product_id)
        REFERENCES Product(product_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT FK_Inventory_Agent FOREIGN KEY (agent_id)
        REFERENCES Agent(agent_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Create Order_Item table with composite PK and FKs
CREATE TABLE Order_Item (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    order_date DATE,
    CONSTRAINT PK_Order_Item PRIMARY KEY (order_id, product_id),
    CONSTRAINT FK_OrderItem_Order FOREIGN KEY (order_id)
        REFERENCES [Order](order_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT FK_OrderItem_Product FOREIGN KEY (product_id)
        REFERENCES Product(product_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);