
CREATE PROCEDURE[Usp_SC_IU_Comm_GroupMemberReference]
	-- =============================================
	-- Author: Aravindhan
	-- Create date	: 30 JAN 2023
	-- Description	: Insert or update Offer  Group Member Reference
	-- =============================================
	@dtTable TT_SC_Comm_GroupMemberReference  READONLY
	

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			IF  EXISTS (Select 1 from @dtTable dt where CommunityGroupMemberRefID = 0)
	
			BEGIN
				
				INSERT INTO [dbo].CommunityGroupMemberReference(
				     CommunityGroupMemberRoleTxnID
					,RefName
					,RefEmail
					,RefPhone
					,IsActive
					)
				SELECT  
					CommunityGroupMemberRoleTxnID
					,RefName
					,RefEmail
					,RefPhone
					,IsActive
				FROM @dtTable WHERE CommunityGroupMemberRefID=0
				SET	@ID = 1
			END

			ELSE
			
			BEGIN
			
			UPDATE [dbo].CommunityGroupMemberReference
							SET CommunityGroupMemberRoleTxnID=a.CommunityGroupMemberRoleTxnID
					,RefName=a.RefName
					,RefEmail=a.RefEmail				
					,RefPhone=a.RefPhone
					,IsActive=a.IsActive
						FROM @dtTable a
							WHERE a.CommunityGroupMemberRefID <> 0
								AND a.CommunityGroupMemberRefID = CommunityGroupMemberReference.CommunityGroupMemberRefID	
				
				SET	@ID = 1
			END
		SELECT @ID;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

