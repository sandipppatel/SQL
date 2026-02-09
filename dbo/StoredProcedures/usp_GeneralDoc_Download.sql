

CREATE PROCEDURE [usp_GeneralDoc_Download] 
/*
Author		:	Shailesh Desai
Created ON.	:	05-10-16
Description :	For Download General File Document
Parameter	:	exec usp_GeneralDoc_Download] 
				@GeneralDocumentsID=1
  
*/
	@PageNo INT = 1
	,@PageSize INT = 10	
	,@GeneralDocumentsID INT = 0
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
						
			FROM GeneralDocuments 
			WHERE GeneralDocumentsID = @GeneralDocumentsID		

		SET NOCOUNT OFF
	END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

