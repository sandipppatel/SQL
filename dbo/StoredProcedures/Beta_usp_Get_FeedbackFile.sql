
CREATE PROCEDURE [Beta_usp_Get_FeedbackFile]
-- =============================================
-- Author: Riyaz 
-- Create date	: 05-18-2016
-- Description	: Get single
-- =============================================
@FeedbackFileTxnID INT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@FeedbackFileTxnID <> 0)
                 BEGIN
                     SELECT		
						FeedbackFileTxnID
						,FeedbackID
						,[FileName]
						,FileType
						,FileExtension
						,FileContent
						,FileUploadedDate
                     FROM FeedbackFileTxn WITH (nolock)
                     WHERE FeedbackFileTxnID = @FeedbackFileTxnID;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

