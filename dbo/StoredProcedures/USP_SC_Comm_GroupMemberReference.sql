
CREATE PROCEDURE [USP_SC_Comm_GroupMemberReference]
 --=============================================
-- Author		: Aravindhan
-- Create date	: 31-JAN-2023
-- Description	: Get all Group Member Reference
-- EXEC USP_SC_Comm_GroupMemberReference 5551,1236
-- =============================================
@CommunityMemberID INT = 0,
@CommunityGroupID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

	DECLARE @CommunityGroupMemberRoleTxnID VARCHAR(10) = NULL
		SELECT [CommunityGroupMemberRefID]
      ,[CommunityGroupMemberRoleTxnID]
      ,[RefName]
      ,[RefEmail]
      ,[RefPhone]
      ,[IsActive]
  FROM [dbo].[CommunityGroupMemberReference] WITH(NOLOCK)
  WHERE CommunityGroupMemberRoleTxnID in (select CommunityGroupMemberRoleTxnID from 
       CommunityGroupMemberRoleTxn 
            WHERE CommunityMemberID=@CommunityMemberID AND CommunityGroupID=@CommunityGroupID) AND IsActive = 1 

	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

