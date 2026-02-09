
CREATE PROCEDURE[Usp_SC_IU_DeactiveGroupInvitation]
-- =============================================
-- Author		:Vishakha Thorave
-- Create date	:02/01/2023
-- Description	:Leave Communuty Group
--Command       :exec Usp_SC_IU_DeactiveCommunityGroup 2
-- =============================================
@InviteId INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
	
		    update InviteCommunityMembers 
			SET
			    IsDeclined = 1
			where 
			    InviteCommunityMemberId = @InviteId 
   
			select 1; 
         END TRY
         BEGIN CATCH
           SELECT 0;
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

