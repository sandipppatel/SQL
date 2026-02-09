

CREATE PROCEDURE [Beta_usp_IU_EmailStatusMaster]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 09/13/2017
	-- Description	: Insert or update EmailStatusMaster for individual 
	/* Select * from EmailStatusMaster
		Parameters	: Exec [Usp_IU_EmailStatusMaster] 
					   @EmailStatusID  = 1
					   ,@EmailStatusText  = N'RE:'
*/
	-- =============================================
	@EmailStatusID INT = 0
	,@EmailStatusText VARCHAR(25) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@EmailStatusText <>''
			AND @EmailStatusText is not null)
		begin
			IF (
					NOT EXISTS (
						SELECT 1
						FROM EmailStatusMaster WITH (NOLOCK)
						WHERE EmailStatusID = @EmailStatusID
						)
					)
				BEGIN
					INSERT INTO [dbo].EmailStatusMaster (EmailStatusText,CompanyID)
					VALUES (RTRIM(LTRIM(@EmailStatusText)),@CompanyID)

					SET @ID = IDENT_CURRENT('EmailStatusMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].EmailStatusMaster
						SET EmailStatusText = RTRIM(LTRIM(@EmailStatusText))
							,CompanyID=@CompanyID
					WHERE EmailStatusID = @EmailStatusID

					SET @ID = @EmailStatusID
				END

			SELECT @ID
		end
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

