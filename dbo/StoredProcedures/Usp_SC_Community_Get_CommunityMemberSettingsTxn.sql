
CREATE PROCEDURE [Usp_SC_Community_Get_CommunityMemberSettingsTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 JAN 2022
-- Description	: Insert or update user preference
-- EXEC Usp_SC_Community_Get_CommunityMemberSettingsTxn 1
-- =============================================
@CommunityMemberID INT=0
AS
BEGIN
	BEGIN TRY 
		SET NOCOUNT ON;
		
		SELECT CommunityMemberSettingsTxnID
			,CommunityMemberID
			,LanguageID=isnull(LanguageID,3)--default english
			,TimeZoneID--=ISNULL(TimeZoneID,15)
			,DateFormat--=ISNULL(DateFormat,'MM/DD/YYYY')
			,TimeFormat--=ISNULL(TimeFormat,'HH:mm tt')
			,CompanyID 
		FROM CommunityMemberSettingsTxn WITH(NOLOCK)
		WHERE CommunityMemberID=@CommunityMemberID 
					
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		SELECT -1;	   
	    EXEC uspErrorHandling;
	END CATCH;
	
END

GO

