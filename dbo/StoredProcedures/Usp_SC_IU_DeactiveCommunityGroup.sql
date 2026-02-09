
CREATE PROCEDURE[Usp_SC_IU_DeactiveCommunityGroup]
-- =============================================
-- Author		:Vishakha Thorave
-- Create date	:02/01/2023
-- Description	:Leave Communuty Group
--Command       :exec Usp_SC_IU_DeactiveCommunityGroup 1 ,3708
-- =============================================
-- Updated By : Haresh Kyada 
-- if Group ID is zero then selected member remove from all group 
@CommunityGroupID	 INT= 0,
@CommunityMemberID	 INT= 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
			IF(@CommunityGroupID>0)
				BEGIN
		 			UPDATE CommunityMemberGroup 
					SET
						IsActive = 0,
						RemovedDate = GetDate()
					where 
						CommunityGroupID = @CommunityGroupID AND
						CommunityMemberID = @CommunityMemberID
				END
			ELSE
				BEGIN
					UPDATE CommunityMemberGroup 
					SET
						IsActive = 0,
						RemovedDate = GetDate()
					WHERE 
						CommunityMemberID = @CommunityMemberID
				END
			 SELECT 1; 
         END TRY
         BEGIN CATCH
			SELECT 0;
			EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

