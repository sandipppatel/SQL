CREATE PROCEDURE [dbo].[Beta_usp_IU_RequirementQuestion]
-- =============================================
--	Author : Haresh Kyada
-- Create date : 21-11-2019
-- Description : Insert/update assessment question on requirement level to display this question on career page when candidate apply on this requirement.
-- =============================================	
	@RequirementQuestionID INT = 0
	,@RequirementID INT=NULL
	,@TimeDuration INT= NULL
	,@IsActive BIT = NULL
	,@CompanyID TINYINT = NULL
	,@RequirementQuestionTxnType RequirementQuestionTxnType READONLY
	,@QuestionChoicesType QuestionChoicesType READONLY	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		IF @RequirementQuestionID>0
			BEGIN


				SELECT @TimeDuration=COUNT(0)*45 FROM @RequirementQuestionTxnType 

				SELECT   @TimeDuration=(@TimeDuration /60/60 % 24)*60 +(@TimeDuration /60 % 60) + CASE WHEN (@TimeDuration% 60)>30 THEN 1 ELSE 0 END
				IF @TimeDuration < 5
				BEGIN
					SET @TimeDuration=5
				END
				UPDATE RequirementQuestion SET TimeDuration=@TimeDuration,IsActive=@IsActive
				WHERE RequirementID=@RequirementID

				SELECT QuestionID into #tmpDelete FROM RequirementQuestionTxn WHERE 
				QuestionID NOT IN (SELECT QuestionID FROM @RequirementQuestionTxnType WHERE  QuestionID > 0 )
				AND RequirementQuestionID=@RequirementQuestionID

				--UPDATE [dbo].RequirementQuestionTxn
				--		SET QuestionText = a.QuestionText
				--			,QuestionTypeID = a.QuestionTypeID							
				--	FROM @RequirementQuestionTxnType a
				--		WHERE a.QuestionID > 0 
				--		AND a.QuestionID = RequirementQuestionTxn.QuestionID
				
				--INSERT INTO RequirementQuestionTxn(QuestionText,QuestionTypeID,RequirementQuestionID,CompanyID)
				--SELECT QuestionText,QuestionTypeID,@RequirementQuestionID,@CompanyID FROM @RequirementQuestionTxnType
				--WHERE QuestionID=0

				--END OF QUESTION

				----ANSWER--
				DELETE FROM QuestionChoices WHERE 
				QuestionChoicesID NOT IN (SELECT QuestionChoicesID FROM @QuestionChoicesType)
				AND QuestionID IN(SELECT QuestionID FROM 
					RequirementQuestionTxn WITH(NOLOCK) 
					WHERE RequirementQuestionID=@RequirementQuestionID)

				--DELETE FROM RequirementQuestionTxn WHERE 
				--QuestionID NOT IN (SELECT QuestionID FROM @RequirementQuestionTxnType WHERE  QuestionID > 0 )
				--AND RequirementQuestionID=@RequirementQuestionID

				

				UPDATE [dbo].QuestionChoices
						SET Choice = a.Choice
							,IsRightChoice = a.IsRightChoice							
					FROM @QuestionChoicesType a
						WHERE a.QuestionChoicesID <> 0 
						AND a.QuestionChoicesID = QuestionChoices.QuestionChoicesID

				--INSERT INTO QuestionChoices(QuestionID,IsRightChoice,Choice,CompanyID)
				--SELECT RT.QuestionID,IsRightChoice,Choice,@CompanyID  FROM @QuestionChoicesType ans
				--	INNER JOIN @RequirementQuestionTxnType ques
				--		ON ques.SequenceNumber=ans.SequenceNumber
				--	INNER JOIN RequirementQuestionTxn RT WITH(NOLOCK)
				--		ON RT.QuestionText=ques.QuestionText
				--	WHERE RT.RequirementQuestionID=@RequirementQuestionID
				--	AND ans.QuestionChoicesID=0
				
				--QUESTION FOR REQ.
				

				--END OF ANSWER

				delete from QuestionChoices where QuestionID in(select QuestionID from #tmpDelete)
				delete from RequirementQuestionTxn where QuestionID in(select QuestionID from #tmpDelete)
				DROP TABLE #tmpDelete
			END
		ELSE
			BEGIN
				INSERT INTO RequirementQuestion(RequirementID,TimeDuration,IsActive,CompanyID)
				VALUES(@RequirementID,@TimeDuration,@IsActive,@CompanyID)

				SET @RequirementQuestionID=IDENT_CURRENT('RequirementQuestion')		

				--INSERT INTO RequirementQuestionTxn(QuestionText,QuestionTypeID,RequirementQuestionID,CompanyID)
				--SELECT QuestionText,QuestionTypeID,@RequirementQuestionID,@CompanyID FROM @RequirementQuestionTxnType

				--INSERT INTO QuestionChoices(QuestionID,IsRightChoice,Choice,CompanyID)
				--SELECT RT.QuestionID,IsRightChoice,Choice,@CompanyID  FROM @QuestionChoicesType ans
				--	INNER JOIN @RequirementQuestionTxnType ques
				--		ON ques.SequenceNumber=ans.SequenceNumber
				--	INNER JOIN RequirementQuestionTxn RT WITH(NOLOCK)
				--		ON RT.QuestionText=ques.QuestionText
				--	WHERE RT.RequirementQuestionID=@RequirementQuestionID
			END
		
		SELECT 0
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO