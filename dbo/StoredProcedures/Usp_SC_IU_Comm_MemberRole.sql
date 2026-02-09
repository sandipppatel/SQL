
CREATE PROCEDURE[Usp_SC_IU_Comm_MemberRole]
-- =============================================
-- Author		:Aravindhan
-- Create date	:24-JAN-2023
-- Description	: Edit role of ammember
--Command       :exec Usp_SC_IU_Comm_MemberRole '3,2', 5551,1185,'tes'
-- =============================================

@CommunityGroupMemberRoleTxnID INT=0
,@CommunityMemberID INT= 0
,@CommunityGroupID INT = 0
,@CommunityRoleID INT=0
,@CreatedBy INT=0
,@IsChecked BIT=0
,@MentorDescription VARCHAR(1000) = NULL
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY		

			Declare @ID INT = 0;
			Declare @IsGroupAdmin bit = 0;			
			Declare	@GroupAdminMemberID INT = 0;			


				SET	 @GroupAdminMemberID  = (Select CreatedBy from CommunityGroupMaster WITH(NOLOCK) where CommunityGroupID = @CommunityGroupID)				

				IF(@GroupAdminMemberID = @CommunityMemberID)
					Set @IsGroupAdmin = 1
				ELSE
					Set @IsGroupAdmin = 0
					
	
		IF(@IsChecked=1)
			BEGIN
				IF(@CommunityGroupMemberRoleTxnID=0 AND NOT EXISTS(SELECT 1 FROM CommunityGroupMemberRoleTxn WITH(NOLOCK) WHERE 
						CommunityRoleID=@CommunityRoleID AND CommunityMemberID=@CommunityMemberID AND MemberActionID != 3   AND CommunityGroupID=@CommunityGroupID))
					BEGIN
						INSERT INTO CommunityGroupMemberRoleTxn(CommunityRoleID,CommunityMemberID,CommunityGroupID,CreatedBy,CreatedDate,MemberActionID)
						VALUES(@CommunityRoleID,@CommunityMemberID,@CommunityGroupID,@CreatedBy,GETDATE(),1) --1 - for pending action 
						SET @ID = IDENT_CURRENT('CommunityGroupMemberRoleTxn')
					
					IF @IsGroupAdmin = 1
						BEGIN
							UPDATE CommunityGroupMemberRoleTxn 
								SET IsApproved = 1,MemberActionID = 2
							Where CommunityGroupMemberRoleTxnID = @ID
						END
					
					END
				ELSE
					BEGIN
						SELECT @ID=CommunityGroupMemberRoleTxnID FROM CommunityGroupMemberRoleTxn WITH(NOLOCK) WHERE 
						CommunityRoleID=@CommunityRoleID AND CommunityMemberID=@CommunityMemberID AND CommunityGroupID=@CommunityGroupID
					END
			END
		ELSE
			BEGIN
				IF EXISTS(SELECT 1 FROM CommunityGroupMemberRoleTxn WITH(NOLOCK) WHERE CommunityGroupMemberRoleTxnID=@CommunityGroupMemberRoleTxnID)
					BEGIN
						SET @ID=-1 -- return minus for check role is deleted and send notification to admin and moderator
					END
				ELSE
					BEGIN
						SET @ID=@CommunityGroupMemberRoleTxnID
					END
				DELETE FROM CommunityGroupMemberReference WHERE CommunityGroupMemberRoleTxnID=@CommunityGroupMemberRoleTxnID
				DELETE FROM CommunityGroupMemberRoleTxn WHERE CommunityGroupMemberRoleTxnID=@CommunityGroupMemberRoleTxnID
			END

		IF @MentorDescription IS NOT NULL AND @IsChecked=1 AND @CommunityRoleID = 4 
			BEGIN
				UPDATE CommunityGroupMemberRoleTxn  SET	Description = @MentorDescription
					Where CommunityMemberID=@CommunityMemberID AND CommunityGroupID=@CommunityGroupID AND @CommunityRoleID = 4 
			END

		SELECT @ID AS ID; 
	END TRY
    BEGIN CATCH
		SELECT 0;
        EXEC uspErrorHandling;
    END CATCH;
  END;

GO

