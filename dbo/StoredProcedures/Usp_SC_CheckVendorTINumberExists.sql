
CREATE PROCEDURE [Usp_SC_CheckVendorTINumberExists]    
-- =============================================    
-- Author:  Aravindhan R    
-- Create date: 2025-10-27    
-- Description: Check FederalID exist or not    
-- EXEC Usp_SC_CheckVendorTINumberExists '26320958' 
-- =============================================    
@VendorTINumber VARCHAR(20) = NULL    
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM VendorTIN WITH (NOLOCK)
        WHERE VendorTINumber IS NOT NULL AND VendorTINumber = @VendorTINumber
    )
    BEGIN
        SELECT 0;
    END
    ELSE
    BEGIN
        SELECT 2;
    END
END;

GO

