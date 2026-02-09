

CREATE PROCEDURE [Beta_usp_IU_Survey_CandidateRepliedWith]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 03/11/2019
-- Description	: Insert or update survey from candidate replied  individual 
-- Parameters	: Exec [Beta_usp_IU_Survey_CandidateRepliedWith] .................

--Modified Date : 19-9-2019
--Sweta Rana 
-- Added [CaseMasterID] for Insert --This is was done for RangamCares Survey
-- =============================================
@CaseMasterID INT=0,
@CandidateRepliedWith CandidateRepliedWithType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		---BEGIN TRANSACTION
		IF  EXISTS (SELECT 1 FROM @CandidateRepliedWith)
			BEGIN
				INSERT INTO [dbo].[CandidateRepliedWith]
					([CandidateID]
					,[SurveyQuestionID]
					,[SurveyOfferedAnswerID]
					,[RepliedWithOtherText]
					,[UserID]
					,[CaseMasterID]
					,[ISSurveyType]
					)
				SELECT CandidateID
					,SurveyQuestionID
					,SurveyOfferedAnswerID
					,RepliedWithOtherText
					,UserID
					,@CaseMasterID
					,ISSurveyType
				FROM @CandidateRepliedWith
			END

			Select top 1 ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),ISNULL(Email,'cm'))AS CandidateName	From CandidateMaster CM WITH(NOLOCK)
			Inner Join @CandidateRepliedWith CRW ON CRW.CandidateID = CM.CandidateID
		--COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		--IF @@ERROR <> 0
		--	ROLLBACK TRANSACTION
			EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

