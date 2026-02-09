CREATE PROCEDURE [Beta_Usp_IU_CandidateResumeForML]
-- =============================================
-- Author : Shailesh Desai
-- Create date : 18 Nov 2020
-- Description : Insert CandidateResume For AI
-- =============================================
-- Add the parameters for the stored procedure here
@AttachmentID		 INT            = 0,
@AttachmentName      VARCHAR(300)   = NULL,
@AttachedDocument    VARBINARY(MAX) = NULL,
@AttachmentExtension VARCHAR(10)    = NULL,
@AttachmentType      VARCHAR(100)   = NULL,
@CreatedBy           INT            = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             
			 EXEC [RangamDocuments].[dbo].[Usp_IU_CandidateResumeForML] 
					@AttachmentID,
					@AttachmentName,
					@AttachedDocument,
					@AttachmentExtension,
					@AttachmentType,
					@CreatedBy,
					@CID = @ID output;
                     
				--SET @ID = IDENT_CURRENT('CandidateResume');
                 
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

