CREATE PROCEDURE [Beta_usp_IU_VendorDocument]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 14/12/2023
	-- Description	: Insert or update vendor for individual 
	/*Parameters	: Exec [Beta_usp_IU_VendorDocument] 
*/
	-- =============================================
	@VendorDocumentID INT = 0
	,@FileDocument VARBINARY(MAX)=NULL
	,@FileType VARCHAR(255) = NULL
	,@FileExtension VARCHAR(10) = NULL
	,@FileName VARCHAR(300) = NULL
	,@DocumentUploadType INT = 0
	,@VendorID INT = 0
	,@IsArchieve BIT=0
	,@UserID INT=0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@VendorDocumentID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM VendorDocument WITH (NOLOCK)
						WHERE VendorDocumentID = @VendorDocumentID
						)
					)
			BEGIN
				INSERT INTO [dbo].VendorDocument (
					VendorID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,DocumentStatus
					,IsArchieve
					,CreatedDate
					,CreatedBy
					,CompanyID
					)
				VALUES (
					 @VendorID	
					,@FileDocument
					,RTRIM(LTRIM(@FileType))
					,RTRIM(LTRIM(@FileExtension))
					,RTRIM(LTRIM(@FileName))
					,@DocumentUploadType
					,@IsArchieve
					,GETDATE()
					,@UserID
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('VendorDocument')
			END
			--ELSE
			--BEGIN

			--UPDATE [dbo].VendorDocument
			--			SET FileDocument = @FileDocument
			--				,FileType = RTRIM(LTRIM(@FileType))
			--				,FileExtension = RTRIM(LTRIM(@FileExtension))
			--				,FileName = RTRIM(LTRIM(@FileName))
			--				,CompanyID=@CompanyID
			--			WHERE VendorDocumentID = @VendorDocumentID
			--	SET @ID = @ClientDocumentID
			--END
		

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

