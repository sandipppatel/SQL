
CREATE PROCEDURE [Usp_IU_ClientIndicatorScoringLog]
--=============================================
--Author		: Surbhi Yadav
--Create date	: 4/22/2021
--Description	: insert and Update ClientIndicatorScoringLog
--Parameters	: Exec [Usp_IU_ClientIndicatorScoringLog] 2933,'TESTING',5,0 -- START TIME
-- Exec [Usp_IU_ClientIndicatorScoringLog] 2933,'TESTING',5,1 -- END TIME
-- Updated by: Suchit Khunt | 26042021
--=============================================	
--DECLARE
@ClientIndicatorScoringLogID INT = 0,
@ClientID INT = 0,
@Source VARCHAR(100) = NULL,
@UserID INT = 0,
@IsCompleted BIT = 0,
@IsActive BIT = 1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		BEGIN
			IF NOT EXISTS (SELECT
						1
					FROM ClientIndicatorScoringLog WITH (NOLOCK)
					WHERE ClientIndicatorScoringLogID = @ClientIndicatorScoringLogID)
			BEGIN
				INSERT INTO [dbo].ClientIndicatorScoringLog ([ClientID],
				[Source],
				[UserID],
				[IsCompleted],
				[startdate],
				[IsActive])
					VALUES (@ClientID, @Source, @UserID, @IsCompleted, GETDATE(), @IsActive)

				SET @ClientIndicatorScoringLogID = IDENT_CURRENT('ClientIndicatorScoringLog');
			END
			ELSE
			BEGIN
				UPDATE [dbo].[ClientIndicatorScoringLog]
				SET enddate = GETDATE()
				   ,IsCompleted = 1
				   ,IsActive = 0
				WHERE ClientIndicatorScoringLogID = @ClientIndicatorScoringLogID
			END
		END
		SELECT @ClientIndicatorScoringLogID AS ClientIndicatorScoringLogID;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;
	END CATCH
	SET NOCOUNT OFF;
END

GO

