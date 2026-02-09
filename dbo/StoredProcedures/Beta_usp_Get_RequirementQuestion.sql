CREATE PROCEDURE [Beta_usp_Get_RequirementQuestion]
-- =============================================
--	Author : Haresh Kyada
-- Create date : 21-11-2019
-- Description : Get assessment question on requirement level to display this question on career page when candidate apply on this requirement.
-- =============================================	
@RequirementID INT=NULL
,@CompanyID TINYINT = NULL	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		
		select RequirementQuestionID,RequirementID,TimeDuration,IsActive,CompanyID 
		FROM RequirementQuestion WITH(NOLOCK) WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID

		--select QuestionID,QuestionText,QuestionTypeID,RequirementQuestionID,CompanyID from RequirementQuestionTxn WITH(NOLOCK)
		--WHERE RequirementQuestionID IN(select RequirementQuestionID
		--FROM RequirementQuestion WITH(NOLOCK) WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID)
		--ORDER BY NEWID()


		select QB.QuestionID,QB.QuestionText,QB.QuestionTypeID,RQ.RequirementQuestionID,RQ.CompanyID 
			from RequirementQuestion RQ WITH(NOLOCK)
			Inner Join RequirementQuestionTxn RQT WITH(NOLOCK) ON RQT.RequirementQuestionID = RQ.RequirementQuestionID
			Inner Join QuestionBank QB  WITH(NOLOCK) ON QB.QuestionID = RQT.QuestionID
			WHERE RQ.RequirementID = @RequirementID AND RQ.CompanyID = @CompanyID
			ORDER BY NEWID()

		SELECT QuestionChoicesID,QuestionID,IsRightChoice,Choice,CompanyID FROM QuestionChoices WITH(NOLOCK)
		WHERE QuestionID IN(
			SELECT QuestionID FROM RequirementQuestionTxn WITH(NOLOCK)
			WHERE RequirementQuestionID IN(select RequirementQuestionID
				FROM RequirementQuestion WITH(NOLOCK) WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID)
			)
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

