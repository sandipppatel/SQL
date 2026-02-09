CREATE PROCEDURE [Beta_usp_IU_RequirementQuestionTxn]
-- =============================================
-- Author : Shailesh Desai
-- Create date : 04-Sept-2020
-- Description : Insert assign question on requirement
-- =============================================	
@QuestionID INT = NULL
,@RequirementID INT = NULL
--,@UserID INT = NULL
,@CompanyID TINYINT = NULL
	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @RequirementQuestionID INT = 0
		DECLARE @QuestionCNT INT = 0

			IF @RequirementID > 0
				BEGIN
					Declare @TimeDuration INT = 0;

					IF EXISTS(Select 1 From RequirementQuestion WITH(NOLOCK) WHERE RequirementID = @RequirementID)
						BEGIN
							SET @QuestionCNT = (SELECT Count(1) FROM RequirementQuestionTxn  WITH(NOLOCK) WHERE RequirementQuestionID = (SELECT  RequirementQuestionID FROM RequirementQuestion WITH(NOLOCK) WHERE RequirementID = @RequirementID))
							SET @QuestionCNT = @QuestionCNT + 1;
							SET @TimeDuration = (@QuestionCNT * 45)
							SELECT @TimeDuration=(@TimeDuration /60/60 % 24)*60 +(@TimeDuration /60 % 60) + CASE WHEN (@TimeDuration% 60)>30 THEN 1 ELSE 0 END
						END

					ELSE
						BEGIN
							SET @TimeDuration = (1 * 45)
							SELECT @TimeDuration=(@TimeDuration /60/60 % 24)*60 +(@TimeDuration /60 % 60) + CASE WHEN (@TimeDuration% 60)>30 THEN 1 ELSE 0 END
						END

				
					IF @TimeDuration < 5
					BEGIN
						SET @TimeDuration = 5
					END

					IF EXISTS(Select 1 From RequirementQuestion WITH(NOLOCK) WHERE RequirementID = @RequirementID)
						BEGIN
							UPDATE RequirementQuestion SET TimeDuration = @TimeDuration
								WHERE RequirementID = @RequirementID
						END
					ELSE
						BEGIN
							INSERT INTO RequirementQuestion(RequirementID,TimeDuration,IsActive,CompanyID)
							VALUES(@RequirementID,@TimeDuration,1,@CompanyID)

							SET @RequirementQuestionID=IDENT_CURRENT('RequirementQuestion')	
						END

					IF(@RequirementQuestionID = 0)
						BEGIN
							SET @RequirementQuestionID = (SELECT top 1 RequirementQuestionID FROM RequirementQuestion WHERE RequirementID = @RequirementID)
						END

					INSERT INTO RequirementQuestionTxn(QuestionID,RequirementQuestionID,CompanyID)
					VALUES(@QuestionID,@RequirementQuestionID,@CompanyID)
					
					SELECT @RequirementQuestionID

				END				
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

