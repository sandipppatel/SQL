


CREATE PROCEDURE [Beta_usp_IU_OnBoardingStatusMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update OnBoardingStatusMaster for individual 
/* 
	Parameters	: Exec [Usp_IU_OnBoardingStatusMaster] 
					@OnBoardingStatusID=1
					,@OnBoardingStatusText=N'test'
*/
-- =============================================
	 @OnBoardingStatusID INT = 0
	,@OnBoardingStatusText VARCHAR(50) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@OnBoardingStatusText<>''
			AND @OnBoardingStatusText is not null)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM OnBoardingStatusMaster WITH (NOLOCK)
						WHERE OnBoardingStatusID = @OnBoardingStatusID
						)
					)
				BEGIN
					INSERT INTO [dbo].OnBoardingStatusMaster (OnBoardingStatusText,CompanyID )
					VALUES (RTRIM(LTRIM(@OnBoardingStatusText)),@CompanyID )

					SET @ID = IDENT_CURRENT('OnBoardingStatusMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].OnBoardingStatusMaster
							SET OnBoardingStatusText = RTRIM(LTRIM(@OnBoardingStatusText))
								,CompanyID=@CompanyID
					WHERE OnBoardingStatusID = @OnBoardingStatusID

					SET @ID = @OnBoardingStatusID
				END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

