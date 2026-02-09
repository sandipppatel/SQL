CREATE PROCEDURE [Beta_usp_GeneralDoc_Download] 
/*
Author		:	Shailesh Desai
Created ON.	:	05-03-2019
Description :	For Download General File Document
Parameter	:	exec Beta_usp_GeneralDoc_Download] 
				@GeneralDocumentsID=1
  
*/
	@PageNo INT = 1
	,@PageSize INT = 10	
	,@GeneralDocumentsID INT = 0
	,@CompanyID tinyint=1
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
				
			SELECT GeneralDocumentsID, 
						DocumentTitle, 
						Description, 
						InUse, 
						FileName,
						FileType, 
						FileExtension, 
						FileContent, 
						FileUploadedDate,
						FileUploadedBy						
			FROM GeneralDocuments  WITH(NOLOCK)
			WHERE GeneralDocumentsID = @GeneralDocumentsID	
			AND CompanyID = @CompanyID	

		SET NOCOUNT OFF
	END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

