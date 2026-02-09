

CREATE PROCEDURE[Usp_SC_IU_UserEmailLocationNotification]
-- =============================================
-- Author:		Aravindhan
-- Create date: 24-OCT-2024
-- Description:	Stores the user's notification preferences in table format.
-- =============================================
/*

DECLARE @UserEmailLocationNotifications UserEmailLocationNotificationType
INSERT INTO @UserEmailLocationNotifications (UserID, CountryID, StateID)
VALUES (7722, 1, 35)
INSERT INTO @UserEmailLocationNotifications (UserID, CountryID, StateID)
VALUES (7722, 1, 33)
INSERT INTO @UserEmailLocationNotifications (UserID, CountryID)
VALUES (7722, 2)

EXEC [Usp_IU_UserEmailLocationNotification] 7722, 2, @UserEmailLocationNotifications, 7722

*/

 
	-- Add the parameters for the stored procedure here
	@UserID int = 0, 
	@JobEmailNotificationTypeID int = 0,
	@UserEmailLocationNotifications AS TT_SC_UserEmailLocationNotificationType READONLY,
	@CreatedBy int = 0

-- EXEC Usp_I_UserEmailLocationNotification @UserID = 613, @JobEmailNotificationTypeID = 2, @CreatedBy = 613

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @locationTable TABLE (rowID INT, countryID INT, stateID INT)
	DECLARE @existingEntries TABLE (userEmailLocationNotificationID INT, countryID INT, stateID INT, isActive bit, processed bit)
	DECLARE @lmin INT, @lmax INT
	DECLARE @countryID INT, @stateID INT
	DECLARE @location nvarchar(100)

	INSERT INTO @locationTable 
	SELECT ROW_NUMBER() OVER(ORDER BY CountryID, StateID), CountryID, StateID
	FROM @UserEmailLocationNotifications

	INSERT INTO @existingEntries
	SELECT UserEmailLocationNotificationID, CountryID, StateID, IsActive, 0
	FROM UserEmailLocationNotification
	WHERE UserID = @UserID

	SET @lmin = 1
	SELECT @lmax = MAX(rowID) FROM @locationTable

	WHILE @lmin <= @lmax
	BEGIN

		SELECT @countryID = CountryID, @stateID = StateID FROM @locationTable
		WHERE rowID = @lmin

		IF (@stateID IS NULL)
		BEGIN

			IF NOT EXISTS (SELECT 1 FROM @existingEntries WHERE countryID = @countryID AND stateID IS NULL)
			BEGIN
				INSERT INTO UserEmailLocationNotification 
					(UserID, 
					JobEmailNotificationTypeID, 
					CountryID, 
					StateID, 
					IsActive, 
					CreatedDate, 
					CreatedBy)
				VALUES 
					(@UserID, 
					@JobEmailNotificationTypeID, 
					@countryID, 
					NULL, 
					1, 
					GETDATE(), 
					@CreatedBy)

			END

			ELSE
			BEGIN
				UPDATE UserEmailLocationNotification
				SET IsActive = 1
				WHERE UserID = @UserID
					AND CountryID = @countryID
					AND StateID IS NULL

				UPDATE @existingEntries
				SET processed = 1
				WHERE countryID = @countryID
					AND stateID IS NULL

			END
		END
		ELSE
		BEGIN


			IF NOT EXISTS (SELECT 1 FROM @existingEntries WHERE CountryID = @countryID AND StateID = @stateID)
			BEGIN

				INSERT INTO UserEmailLocationNotification 
					(UserID, 
					JobEmailNotificationTypeID, 
					CountryID, 
					StateID, 
					IsActive, 
					CreatedDate, 
					CreatedBy)
				VALUES 
					(@UserID, 
					@JobEmailNotificationTypeID, 
					@countryID, 
					@stateID, 
					1, 
					GETDATE(), 
					@CreatedBy)

			END
			ELSE
			BEGIN

				UPDATE UserEmailLocationNotification
				SET IsActive = 1
				WHERE UserID = @UserID
					AND CountryID = @countryID
					AND StateID = @stateID

				UPDATE @existingEntries
				SET processed = 1
				WHERE countryID = @countryID
					AND stateID = @stateID

			END
		END

		SET @lmin = @lmin + 1

	END

	UPDATE UserEmailLocationNotification
	SET IsActive = 0
	WHERE UserEmailLocationNotificationID IN 
		(SELECT userEmailLocationNotificationID 
		FROM @existingEntries 
		WHERE processed = 0)

END

GO

