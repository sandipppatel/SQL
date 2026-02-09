CREATE PROCEDURE [dbo].[Beta_usp_IU_Assign_RequirementQuestion]
-- =============================================
-- Author : Haresh Kyada
-- Create date : 11-12-2019
-- Description : select the set of question based on existing assessment bank and insert on current requirement
-- =============================================	
@RequirementID INT=NULL
,@AssignRequirementID INT=NULL
,@CompanyID TINYINT = NULL	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		IF NOT EXISTS(SELECT 1 FROM RequirementQuestion WITH(NOLOCK) WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID)
			BEGIN
				IF @AssignRequirementID>0
					BEGIN
						DECLARE @RequirementQuestionID INT=0
				
						INSERT INTO RequirementQuestion(RequirementID,TimeDuration,IsActive,CompanyID)
						SELECT @RequirementID,TimeDuration,1,@CompanyID FROM RequirementQuestion WITH(NOLOCK)
						WHERE RequirementID=@AssignRequirementID AND CompanyID=@CompanyID
				
						SET @RequirementQuestionID=IDENT_CURRENT('RequirementQuestion')	
						IF(@RequirementQuestionID>0)
							BEGIN
						
								SELECT ROW_NUMBER() OVER (ORDER BY QuestionID) RowNum,
									QuestionID,null as QuestionText,0 as QuestionTypeID
								INTO #tmpQuestion FROM RequirementQuestionTxn RQT WITH(NOLOCK)
									INNER JOIN RequirementQuestion RQ WITH(NOLOCK)
										ON RQ.RequirementQuestionID=RQT.RequirementQuestionID
								WHERE RQ.RequirementID=@AssignRequirementID AND RQT.CompanyID=@CompanyID
						
								DECLARE @min INT=1,@max INT=0

								SELECT @max=MAX(rownum) FROM #tmpQuestion

								WHILE(@min<=@max)
									BEGIN
										DECLARE @QuestionID INT=0,@NewQuestionID INT=0
								
										INSERT INTO RequirementQuestionTxn(RequirementQuestionID,CompanyID)
										SELECT  @RequirementQuestionID,@CompanyID 
											FROM #tmpQuestion  
											WHERE RowNum=@min
								
										SET @NewQuestionID=IDENT_CURRENT('RequirementQuestionTxn')	
								
										IF(@NewQuestionID>0)
											BEGIN
												SELECT @QuestionID=QuestionID FROM #tmpQuestion  WHERE RowNum=@min
										
												INSERT INTO QuestionChoices(QuestionID,IsRightChoice,Choice,CompanyID)
												SELECT @NewQuestionID,IsRightChoice,Choice,@CompanyID 
												FROM QuestionChoices WITH(NOLOCK)
												WHERE QuestionID=@QuestionID		
											END								

										SET @min=@min+1
								END						
							DROP TABLE #tmpQuestion
							SELECT 1
						END
					END
				SELECT -2
			END
		ELSE
			BEGIN
				SELECT -1
			END		
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO