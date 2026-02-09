

CREATE PROCEDURE [Beta_usp_IU_ClientJobTitleTxn]
-- =============================================
-- Author :	HARESH KYADA 
-- Create date	: 03/02/2021
-- Description	: Insert or update job title wise talent pool  for individual  client
-- =============================================
@ClientJobTitleTxnID INT=0
,@JobTitleID INT=0
,@ClientID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT

		IF (@JobTitleID>0)
			BEGIN
				IF (NOT EXISTS (
						SELECT 1
						FROM ClientJobTitleTxn WITH (NOLOCK)
						WHERE JobTitleID= @JobTitleID AND ClientID=@ClientID
						)
					)
				BEGIN
					INSERT INTO [dbo].ClientJobTitleTxn (JobTitleID,ClientID,CompanyID)
					VALUES (@JobTitleID,@ClientID,@CompanyID)

					SET @ID = IDENT_CURRENT('ClientJobTitleTxn')
				END			
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

