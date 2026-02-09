
CREATE PROCEDURE [Usp_SC_Community_U_UnbloackMember]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 13 JAN 2023
-- Description	: unblocked member
-- EXEC Usp_SC_Community_U_UnbloackMember 
-- =============================================
@CommunityMemberID INT=0
,@CommunityMemberBlockedMemberTxnID INT=0
AS
BEGIN
	BEGIN TRY 
		SET NOCOUNT ON;
		
		DECLARE @CompanyID INT=1
				
		IF EXISTS(SELECT TOP 1 CommunityMemberID FROM CommunityMemberBlockedMemberTxn WITH(NOLOCK) WHERE CommunityMemberBlockedMemberTxnID = @CommunityMemberBlockedMemberTxnID)		
			BEGIN
				DELETE FROM CommunityMemberBlockedMemberTxn 
				WHERE CommunityMemberBlockedMemberTxnID = @CommunityMemberBlockedMemberTxnID 
				SELECT @CommunityMemberID
			END		
		ELSE
			BEGIN
				SELECT 0
			END	
					
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		SELECT -1;	   
	    EXEC uspErrorHandling;
	END CATCH;
	
END

GO

