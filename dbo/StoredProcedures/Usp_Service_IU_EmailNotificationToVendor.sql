CREATE PROCEDURE [Usp_Service_IU_EmailNotificationToVendor]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 20-Jan-16
	-- Description	: Insert or update EmailNotificationToVendor for individual 
	--Parameters	: Exec [Usp_Service_IU_EmailNotificationToVendor] 
	-- =============================================
	@EmailToVendorID INT
	,@IsEmailSent BIT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (NOT EXISTS (SELECT 1 FROM EmailNotificationToVendor WITH (NOLOCK) WHERE EmailToVendorID = @EmailToVendorID))
		BEGIN
			INSERT INTO [dbo].EmailNotificationToVendor (
				EmailToVendorID
				,ActualSendDatetime
				,IsEmailSent
				)
			VALUES (
				@EmailToVendorID
				,GETDATE()
				,@IsEmailSent
				)

			SET @ID = IDENT_CURRENT('EmailNotificationToVendor')
		END
		ELSE
		BEGIN
			UPDATE [dbo].EmailNotificationToVendor
			SET EmailToVendorID = @EmailToVendorID
				,ActualSendDatetime = GETDATE()
				,IsEmailSent = @IsEmailSent
			WHERE EmailToVendorID = @EmailToVendorID

			SET @ID = @EmailToVendorID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

