


CREATE PROCEDURE [Beta_usp_IU_ClientSkillTxn]
-- =============================================
-- Author :	HARESH KYADA 
-- Create date	: 03/02/2021
-- Description	: Insert or update skill wise talent pool  for individual  client
-- =============================================
@ClientSkillTxnID INT=0
,@SkillID INT=0
,@ClientID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT

		IF (@SkillID>0)
			BEGIN
				IF (NOT EXISTS (
						SELECT 1
						FROM ClientSkillTxn WITH (NOLOCK)
						WHERE SkillID= @SkillID AND ClientID=@ClientID
						)
					)
				BEGIN
					INSERT INTO [dbo].ClientSkillTxn (SkillID,ClientID,CompanyID)
					VALUES (@SkillID,@ClientID,@CompanyID)

					SET @ID = IDENT_CURRENT('ClientSkillTxn')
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

