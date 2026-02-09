
CREATE PROCEDURE[Usp_SC_IU_Community_CommunityGroupMemberRoleTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06 FEB 2023
-- Description	: Edit role of ammember
-- Command      : exec Usp_SC_IU_Community_CommunityGroupMemberRoleTxn '3,2', 5551,1185,'tes'
-- =============================================
@CommunityGroupMemberRoleTxnID INT=0
,@CommunityMemberID INT= 0
,@CommunityGroupID INT = 0
,@CommunityRoleID INT=0
,@CreatedBy INT=0
,@IsChecked BIT=0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY		

		 Declare @ID INT = 0;
	
		IF(@IsChecked=1)
			BEGIN
				IF(@CommunityGroupMemberRoleTxnID=0 AND NOT EXISTS(SELECT 1 FROM CommunityGroupMemberRoleTxn WITH(NOLOCK) WHERE 
						CommunityRoleID=@CommunityRoleID AND CommunityMemberID=@CommunityMemberID AND CommunityGroupID=@CommunityGroupID))
					BEGIN
						INSERT INTO CommunityGroupMemberRoleTxn(CommunityRoleID,CommunityMemberID,CommunityGroupID,CreatedBy,CreatedDate,IsApproved,MemberActionID)
						VALUES(@CommunityRoleID,@CommunityMemberID,@CommunityGroupID,@CreatedBy,GETDATE(),1,1) --1 - for pending action 
						SET @ID = IDENT_CURRENT('CommunityGroupMemberRoleTxn')
					END
				ELSE
					BEGIN
						SELECT @ID=CommunityGroupMemberRoleTxnID FROM CommunityGroupMemberRoleTxn WITH(NOLOCK) WHERE 
						CommunityRoleID=@CommunityRoleID AND CommunityMemberID=@CommunityMemberID AND CommunityGroupID=@CommunityGroupID
						UPDATE CommunityGroupMemberRoleTxn 
							SET MemberActionID=1--pending
							,CreatedBy=@CreatedBy
							,CreatedDate=GETDATE()
						WHERE CommunityGroupMemberRoleTxnID=@ID
					END
			END
		ELSE
			BEGIN
				SET @ID=@CommunityGroupMemberRoleTxnID
				DELETE FROM CommunityGroupMemberReference WHERE CommunityGroupMemberRoleTxnID=@CommunityGroupMemberRoleTxnID
				DELETE FROM CommunityGroupMemberRoleTxn WHERE CommunityGroupMemberRoleTxnID=@CommunityGroupMemberRoleTxnID
			END

			SELECT @ID AS ID; 
	END TRY
    BEGIN CATCH
		SELECT 0;
        EXEC uspErrorHandling;
    END CATCH;
  END;

GO

