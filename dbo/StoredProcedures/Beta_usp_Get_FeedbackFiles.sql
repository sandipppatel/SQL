
CREATE PROCEDURE [Beta_usp_Get_FeedbackFiles]
-- =============================================
-- Author: Riyaz 
-- Create date	: 05-18-2016
-- Description	: Get files for feedback
-- =============================================
@FeedBackID              INT = 0,
@FeedbackByAnotherUserID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@FeedBackID <> 0)
                 BEGIN
                     SELECT FeedbackFileTxnID
						,FeedbackID
						,[FileName]
						,FileType
						,FileExtension
						,FileContent
						,FileUploadedDate
                     FROM FeedbackFileTxn WITH (nolock)
                     WHERE FeedbackID = @FeedBackID;
                 END;
             ELSE
                 BEGIN
                     SELECT 
						FFT.FeedbackFileTxnID
						,FFT.FeedbackID
						,FFT.[FileName]
						,FFT.FileType
						,FFT.FileExtension
						,FFT.FileContent
						,FFT.FileUploadedDate
						,AFT.AnotherUserFileTXNID
						,AFT.FeedbackByAnotherUserID
						,AFT.FeedbackFileTxnID
                     FROM FeedbackFileTxn FFT  WITH(NOLOCK)
                          INNER JOIN AnotherUserFileTXN AFT  WITH(NOLOCK) ON AFT.FeedbackFileTxnID = FFT.FeedbackFileTxnID
                     WHERE FeedbackByAnotherUserID = @FeedbackByAnotherUserID;				 
				 --WHERE AFT.FeedbackFileTxnID = @FeedbackByAnotherUserID
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

