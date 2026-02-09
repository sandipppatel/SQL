
CREATE PROCEDURE [Usp_SC_Community_IU_CommunityMemberNotificationPreferencesTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 DEC 2022
-- Description	: Update Member notification preference
-- EXEC Usp_SC_Community_Get_CommunityMemberNotificationPreferencesTxn 1
-- =============================================
@CommunityMemberID INT=0
,@CommunityPreferencesTxn TT_SC_CommunityNotificationPreferencesTxn READONLY
AS
BEGIN
	BEGIN TRY 
		SET NOCOUNT ON;
			
		IF (@CommunityMemberID>0)
			BEGIN
				INSERT INTO CommunityMemberNotificationPreferencesTxn(CommunityMemberID,CommunityNotificationPreferencesID,IsActive,CreatedDate)
				SELECT @CommunityMemberID,CommunityNotificationPreferencesID,IsActive,GETDATE()
				FROM @CommunityPreferencesTxn
				WHERE CommunityNotificationPreferencesID 
					NOT IN(SELECT CommunityNotificationPreferencesID FROM CommunityMemberNotificationPreferencesTxn WITH(NOLOCK) WHERE CommunityMemberID=@CommunityMemberID)

				UPDATE [dbo].CommunityMemberNotificationPreferencesTxn
						SET IsActive = a.IsActive												
					FROM @CommunityPreferencesTxn a
						WHERE a.CommunityNotificationPreferencesID <> 0  AND a.CommunityNotificationPreferencesID IS NOT NULL
							AND a.CommunityNotificationPreferencesID = CommunityMemberNotificationPreferencesTxn.CommunityNotificationPreferencesID
						AND CommunityMemberID=@CommunityMemberID
			END
		SELECT @CommunityMemberID
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	
END

GO

