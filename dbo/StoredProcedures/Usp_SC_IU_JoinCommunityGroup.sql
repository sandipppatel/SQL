
CREATE PROCEDURE[Usp_SC_IU_JoinCommunityGroup]
-- =============================================
-- Author		:Vishakha Thorave
-- Create date	:02/01/2023
-- Description	:Leave Communuty Group
--Command       :exec Usp_SC_IU_DeactiveCommunityGroup 1 ,3708
-- =============================================
@CommunityGroupID INT = 0,
@CommunityMemberID INT = 0,
@CommunityUserID INT = 0,
@CommunityRoleID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

		 IF NOT EXISTS( select 1 from CommunityMemberGroup 
		               where 
					   CommunityGroupID = @CommunityGroupID and 
					   CommunityMemberID = @CommunityMemberID)
         BEGIN
		   Insert Into CommunityMemberGroup
		     (CommunityGroupID,
	          CommunityMemberID,
		      JoinedDate,
			  RemovedDate,
		      AddedBy,	
		      IsActive)
		  values
		      (@CommunityGroupID,
              @CommunityMemberID,
		      GetDate(),
			  GetDate(),
		      @CommunityUserID,
		      1)
         END
		 ELSE
		  BEGIN
		   update CommunityMemberGroup 
			SET
			    IsActive = 1,
			    JoinedDate = GetDate()
			where 
			    CommunityGroupID = @CommunityGroupID and
			    CommunityMemberID = @CommunityMemberID
         END

		 Insert Into CommunityGroupMemberRoleTxn
		     (CommunityGroupID,
	          CommunityMemberID,
		      CommunityRoleID)
		   values
		      (@CommunityGroupID,
              @CommunityMemberID,
		      @CommunityRoleID)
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

