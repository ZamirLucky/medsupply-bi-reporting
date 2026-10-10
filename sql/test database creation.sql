USE MedSupply_DW;
GO

SELECT COUNT(*) AS dim_date_count FROM dw.dim_date;
SELECT COUNT(*) AS dim_product_count FROM dw.dim_product;
SELECT COUNT(*) AS dim_facility_count FROM dw.dim_facility;
SELECT COUNT(*) AS fact_orders_count FROM dw.fact_orders;