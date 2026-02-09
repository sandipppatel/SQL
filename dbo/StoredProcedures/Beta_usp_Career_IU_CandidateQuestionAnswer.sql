CREATE PROCEDURE [Beta_usp_Career_IU_CandidateQuestionAnswer]
-- =============================================
--	Author : Haresh Kyada
-- Create date : 21-11-2019
-- Description : Insert/update assessment question Answer on requirement level by candidate attemp screening test
-- =============================================	
	@CandidateID INT= NULL	
	,@RequirementID INT=NULL	
	,@QuestionChoicesType QuestionChoicesType READONLY	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		IF @CandidateID>0 AND @RequirementID>0
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM CandidateQuestionAnswer WITH(NOLOCK) 
					WHERE CandidateID=@CandidateID AND RequirementID=@RequirementID)
					BEGIN						
						INSERT INTO CandidateQuestionAnswer(CandidateID,RequirementID,QuestionID,QuestionChoicesID) 
						SELECT @CandidateID,@RequirementID,QuestionID,QuestionChoicesID FROM @QuestionChoicesType WHERE IsRightChoice=1				
					END	
				--move candidate on rejection stage based on result if result 
				--If result >=50 % then move to assessment -> tag/comments with Auto Assessment clear, 
				--if result <50% then move to rejected -> tag/comments with Assessment failed
				DECLARE @weightage FLOAT=100;
				DECLARE @Percentage FLOAT=0;
				;WITH results AS (SELECT cqa.CandidateID, cqa.QuestionChoicesID,qc.IsRightChoice,cqa.RequirementID,rqt.QuestionID
					,ROW_NUMBER() OVER(PARTITION BY rqt.QuestionID ORDER BY rqt.QuestionID ASC) RowNum
					,CASE WHEN IsRightChoice=1 THEN 100 ELSE 0 END AS ans
					FROM RequirementQuestion RQ WITH(NOLOCK)
					INNER JOIN RequirementQuestionTxn RQT WITH(NOLOCK)
						ON RQT.RequirementQuestionID=RQ.RequirementQuestionID
					LEFT JOIN CandidateQuestionAnswer CQA WITH(NOLOCK)
						ON rq.RequirementID=CQA.RequirementID
							AND RQT.QuestionID=CQA.QuestionID 
							AND candidateID=@CandidateID
					LEFT JOIN QuestionChoices QC WITH(NOLOCK) 
						ON qc.QuestionID=RQT.QuestionID 
						AND qc.QuestionChoicesID=CQA.QuestionChoicesID 
					where RQ.RequirementID=@RequirementID
				),
				final AS (SELECT SUM(ans)/COUNT(0) AS Answer
				,CAST(@weightage /CAST((SELECT COUNT(0) FROM results WHERE RowNum=1) AS FLOAT) AS FLOAT)/COUNT(0) AS weightage
				FROM results
				GROUP BY QuestionID
				)
				
				SELECT @Percentage=SUM(WEIGHTAGE) FROM final WHERE Answer>0
				
				--move candidate to rejection based on result 
				DECLARE @SelectionID INT=0
				DECLARE @CompanyID INT=0
				SELECT @SelectionID=SelectionID,@CompanyID=CompanyID from Selection WITH(NOLOCK) 
						WHERE CandidateID=@CandidateID AND RequirementID=@RequirementID
						
				IF(@Percentage>50)
					BEGIN
						update Selection SET PriorityID=5 where SelectionID=@SelectionID
						print 'mark candidte clear assessment test'
					END
				ELSE
					BEGIN
						print 'move candidate in rejection stage because assessment test is not clear'
												
						DECLARE @MultipleSelectionID INT=0
						
						IF(@SelectionID>0)
							BEGIN
								insert into MultipleSelection(
								ActionTaken
								,ActionTakenDate
								,UserID
								,SelectionID
								,CreationDate
								,CompanyID)	
								VALUES(9
								,GETDATE()
								,55
								,@SelectionID
								,GETDATE()
								,@CompanyID)
								
								SET @MultipleSelectionID=IDENT_CURRENT('MultipleSelection')		
								IF (@MultipleSelectionID>0)
									BEGIN
										INSERT INTO RejectedMaster(
											RejectedComment
											,RejectedFromAction
											,MultipleSelectionID
											,ReasonID
											,CompanyID)
										VALUES('candidate not clear the screening test on requirement'
										,1
										,@MultipleSelectionID
										,21 --Others
										,@CompanyID
										)

									END
							END
					END
			END
		SELECT 0
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

