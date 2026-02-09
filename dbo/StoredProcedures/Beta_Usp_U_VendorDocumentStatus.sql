

CREATE PROCEDURE [Beta_Usp_U_VendorDocumentStatus]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 18 Dec 2023
	-- Description	: Update Vendor Document  status for individual Vendor DocumentID
	--Parameters	: Exec [Beta_Usp_U_VendorDocumentStatus] @VendorDocumentID=1,@IsArchieve=1,@UserID=2374,@CompanyID=1
	-- =============================================
	@VendorDocumentID INT = 0,
	@IsArchieve tinyint=0,
	@UserID INT=0,
	@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@IsArchieve=1)
		BEGIN
			IF EXISTS( SELECT 1 FROM VendorDocument WITH (NOLOCK) where VendorDocumentID=@VendorDocumentID And CompanyID=@CompanyID)
			BEGIN
				Update VendorDocument Set DocumentStatus=0 , IsArchieve=@IsArchieve ,ModifiedBy=@UserID,ModifiedDate=GETDATE()
				WHERE VendorDocumentID=@VendorDocumentID And CompanyID=@CompanyID
			END
		END
		ELSE
			BEGIN
			IF EXISTS( SELECT 1 FROM VendorDocument WITH (NOLOCK) where VendorDocumentID=@VendorDocumentID And CompanyID=@CompanyID)
				BEGIN	
					Update VendorDocument Set DocumentStatus=1 , IsArchieve=@IsArchieve,ModifiedBy=@UserID,ModifiedDate=GETDATE()
					WHERE VendorDocumentID=@VendorDocumentID And CompanyID=@CompanyID
				END
			END

		

		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

