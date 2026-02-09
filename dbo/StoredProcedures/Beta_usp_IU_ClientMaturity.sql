

CREATE PROCEDURE [Beta_usp_IU_ClientMaturity]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/12/2017
-- Description	: Insert or update ClientMaturity  
/* 
	Parameters	: Exec [Usp_IU_ClientClientMaturity] 
					@ClientMaturityID=1
					,@MaturityText=N'New'
					,@MaturityDescription=N''
*/
-- =============================================
	@ClientMaturityID INT=0
	,@MaturityText VARCHAR(25) = ''
	,@MaturityValue int = 0
	,@MaturityDescription VARCHAR(50) =''
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@ClientMaturityID=0 OR
				NOT EXISTS (
					SELECT 1
					FROM ClientMaturity WITH (NOLOCK)
					WHERE ClientMaturityID = @ClientMaturityID
					)
				)
			BEGIN
				INSERT INTO [dbo].ClientMaturity (
					MaturityText
					,MaturityValue
					,MaturityDescription
					,CompanyID
					)
				VALUES (
					RTRIM(LTRIM(@MaturityText))
					,@MaturityValue
					,RTRIM(LTRIM(@MaturityDescription))
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('ClientMaturity')
			END
		ELSE
			BEGIN
				UPDATE [dbo].ClientMaturity
				SET MaturityText = RTRIM(LTRIM(@MaturityText))
				   ,MaturityValue=@MaturityValue
				   ,MaturityDescription = RTRIM(LTRIM(@MaturityDescription))
				   ,CompanyID=@CompanyID
				WHERE ClientMaturityID = @ClientMaturityID

				SET @ID = @ClientMaturityID
			END

		SELECT @ID

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

