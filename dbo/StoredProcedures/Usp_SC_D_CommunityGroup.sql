
CREATE PROCEDURE [Usp_SC_D_CommunityGroup]
-- =============================================
-- Author		:Vishakha Thorave
-- Create date	:02/01/2023
-- Description	:Leave Communuty Group
--Command       :exec Usp_SC_IU_DeactiveCommunityGroup 1 ,3708
-- =============================================
@CommunityGroupID	 INT= 0,
@UserId	 INT= 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

		 	update CommunityGroupMaster 
			SET
			    IsActive = 0,
			    ModifiedBy =@UserId,
				ModifiedDate =GETDATE()
			where 
			    CommunityGroupID = @CommunityGroupID 			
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

