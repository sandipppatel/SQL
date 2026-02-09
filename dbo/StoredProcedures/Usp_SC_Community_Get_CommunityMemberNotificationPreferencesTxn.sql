
CREATE PROCEDURE [Usp_SC_Community_Get_CommunityMemberNotificationPreferencesTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 DEC 2022
-- Description	: Get member preference
-- EXEC Usp_SC_Community_Get_CommunityMemberNotificationPreferencesTxn 1
-- =============================================
@CommunityMemberID INT=0
AS
BEGIN
	BEGIN TRY 
		SET NOCOUNT ON;
			
		SELECT CNPM.CommunityNotificationPreferencesID
			,CNPM.CommunityNotificationPreferencesText
			,CMTxn.CommunityMemberNotificationPreferencesTxnID
			,CMTxn.IsActive
		FROM CommunityNotificationPreferencesMaster CNPM WITH(NOLOCK)
		LEFT JOIN CommunityMemberNotificationPreferencesTxn CMTxn WITH(NOLOCK)
			ON CNPM.CommunityNotificationPreferencesID=CMTxn.CommunityNotificationPreferencesID AND CMTxn.CommunityMemberID=@CommunityMemberID
					
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	
END

GO

