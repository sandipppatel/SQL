
CREATE PROCEDURE [Usp_SC_Community_IU_CommunityMemberSettingsTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 DEC 2022
-- Description	: Insert or update user preference
-- EXEC Usp_SC_Community_IU_CommunityMemberSettingsTxn 1, 6, 'MM/DD/YYYY','HH:MM tt'
-- =============================================
@CommunityMemberID INT=0
,@LanguageID INT=0
,@TimeZoneID INT=0
,@DateFormat VARCHAR(50) = NULL
,@TimeFormat VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY 
		SET NOCOUNT ON;
		
		DECLARE @CompanyID INT=1

		IF @LanguageID=0
			BEGIN
				SET @LanguageID=NULL
			END
		IF @TimeZoneID=0
			BEGIN
				SET @TimeZoneID=NULL
			END

		IF NOT EXISTS(SELECT TOP 1 CommunityMemberID FROM CommunityMemberSettingsTxn WITH(NOLOCK) WHERE CommunityMemberID = @CommunityMemberID)		
			BEGIN
				INSERT INTO CommunityMemberSettingsTxn(
					CommunityMemberID
					,LanguageID
					,TimeZoneID
					,DateFormat
					,TimeFormat
					,CompanyID)
				VALUES(@CommunityMemberID
					,@LanguageID
					,@TimeZoneID
					,@DateFormat
					,@TimeFormat
					,@CompanyID)
			END
		ELSE
			BEGIN
				UPDATE CommunityMemberSettingsTxn
					SET LanguageID=@LanguageID
					,TimeZoneID=@TimeZoneID
					,DateFormat=@DateFormat
					,TimeFormat=@TimeFormat
				WHERE CommunityMemberID = @CommunityMemberID
			END
				
		DECLARE @UserID INT=0
		
		SELECT @UserID=UserID FROM UserCommunityMappingTxn WITH(NOLOCK) WHERE CommunityMemberID=@CommunityMemberID

		IF(@UserID>0 AND @LanguageID IS NOT NULL AND @TimeZoneID IS NOT NULL)
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM LocalSettings WITH(NOLOCK) WHERE UserID=@USerID)
					BEGIN
						INSERT INTO LocalSettings(
							TimeZone
							,DateFormat
							,TimeFormat
							,WeekDay
							,Calender
							,Language
							,CreatedBy
							,CreatedDate
							,UserID)
						VALUES(@TimeZoneID							
							,@DateFormat
							,@TimeFormat
							,1
							,1
							,@LanguageID
							,@UserID
							,GETDATE()
							,@UserID
						)
					END
				ELSE
					BEGIN
						UPDATE LocalSettings 
							SET TimeZone=@TimeZoneID
							,DateFormat=@DateFormat
							,TimeFormat=@TimeFormat
							,Language=@LanguageID
						WHERE UserID=@UserID
					END
			END
		SELECT @CommunityMemberID
					
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		SELECT -1;	   
	    EXEC uspErrorHandling;
	END CATCH;
	
END

GO

