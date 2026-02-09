
CREATE PROCEDURE [Usp_SC_Get_CommunityEventAttachment]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 04 JAN 2023
-- Description	:	Get event detail for view
-- =============================================
@EventAttachmentID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
		    BEGIN TRY			            
				
				SELECT EventAttachmentID
					,EventID
					,CommunityMemberID
					,FileName
					,FileExtension
					,FileType
					,FileContent
				FROM CommunityEventAttachment WITH(NOLOCK) WHERE  EventAttachmentID=@EventAttachmentID			 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END


	 


	 select * from Communityeventstatusmaster

GO

