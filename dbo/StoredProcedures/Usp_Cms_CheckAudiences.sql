


CREATE  PROCEDURE [dbo].[Usp_Cms_CheckAudiences]
-- =============================================
-- Author : Nehal T
-- Create date : 5/29/2025
-- Description : Check duplicate Audiences
-- Either EMAIL or PHONE or BOTH have changed - it will consider as new record and save it in database
-- ALSO ONLY EMAIL CHANGED - it will consider as new record and save it in database
-- OR ONLY PHONE CHANGED - it will consider as new record and save it in database
-- =============================================
	@Audiences Cms_AudienceType READONLY	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		BEGIN
			SELECT [FirstName]
				,[LastName]
				,[Email]
				,[Phone]
				,[Location]
				,[Skills]
				,[Source]
				,[IsSubscribedEmail]
				,[IsSubscribedSMS]
				,[CreatedAt]
				FROM @Audiences a
				WHERE NOT EXISTS (SELECT [Email] 
									FROM Cms_CampaignAudience b 
									WHERE a.[Email] = b.[Email]
									AND a.[Phone] = b.[Phone]);
		 END
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

