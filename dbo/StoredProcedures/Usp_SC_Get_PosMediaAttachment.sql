
CREATE PROCEDURE [Usp_SC_Get_PosMediaAttachment]
-- ==========================================================================
-- Desc:        Gets the Post Media entry for the input PostMediaID.
-- Auth:        Aravindhan
-- Date:        08-FEB-2022
-- Params:  
--   @PostMediaAttachmentID = The input PostMediaID.
-- Return: Post Media attachment.
-- ==========================================================================
-- Change History
-- ==========================================================================
-- CR       Date            Author              Description (why the change)

-- ==========================================================================
@PostMediaAttachmentID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
		    BEGIN TRY			            				
		SELECT top 5
			PM.PostMediaID
		   ,PM.PostID
		   ,PM.MediaTypeID
		   ,PM.MediaContent
		   ,PM.MediaName
		   ,PM.MediaExtension
		   ,PM.MediaType
		FROM PostMedia PM WITH (NOLOCK)
		WHERE PM.PostMediaID  = @PostMediaAttachmentID
					 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

