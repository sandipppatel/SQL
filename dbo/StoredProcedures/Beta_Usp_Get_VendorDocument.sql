CREATE PROCEDURE [Beta_Usp_Get_VendorDocument]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 18 Dec 2023
	-- Description	: Vendor  Document for individual Vendor DocumentID
	--Parameters	: Exec [Beta_Usp_Get_VendorDocument] @VendorDocumentID=1
	-- =============================================
	@VendorDocumentID INT = 0,
	@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT VendorDocumentID
		       ,FileDocument
		       ,FileType
		       ,FileExtension
		       ,[FileName]
		       ,VD.DocumentStatus
		       ,VD.IsArchieve
		       ,CreatedDate=convert(varchar(12),VD.CreatedDate,101)
		       ,CreatedByUserName=CRUM.DisplayUserName
		       ,VD.ModifiedDate
		       ,ModifiedByUserName=MRUM.DisplayUserName				
		FROM VendorDocument VD WITH (NOLOCK)
		   Left Join UserMaster CRUM WITH (NOLOCK) on VD.CreatedBy=CRUM.userID
		   Left Join UserMaster MRUM WITH (NOLOCK) on VD.ModifiedBy=MRUM.userID
		WHERE VendorDocumentID = @VendorDocumentID
		     AND VD.CompanyID=@CompanyID

		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

