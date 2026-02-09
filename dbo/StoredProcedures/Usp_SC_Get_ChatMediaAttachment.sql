
CREATE PROCEDURE [Usp_SC_Get_ChatMediaAttachment]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 9th March 2023
-- Description:	GEt Media files
-- Parameters: Usp_SC_Get_ChatMediaAttachment
-- =============================================
-- Add the parameters for the stored procedure here
@ChatMediaAttachmentID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
		    BEGIN TRY			            				
		SELECT top 5
			CommunityChatAttachmentID AS PostMediaID
		   ,CommunityChatID AS PostID		   
		   ,FileContent AS MediaContent
		   ,FileName AS MediaName
		   ,FileExtension AS MediaExtension
		   ,FileType AS MediaType
		FROM CommunityChatAttachment WITH (NOLOCK)
		WHERE CommunityChatAttachmentID  = @ChatMediaAttachmentID
					 							 			             
            END TRY
         BEGIN CATCH
             EXEC USP_SC_ErrorHandling
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

