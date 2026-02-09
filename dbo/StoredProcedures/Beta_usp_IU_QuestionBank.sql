CREATE PROCEDURE [Beta_usp_IU_QuestionBank]
-- =============================================
--	Author : Shailesh Desai
-- Create date : 02-Sept-2020
-- Description : Insert/update question bank 
-- =============================================	
	
	@QuestionID INT = 0	
	,@CategoryID INT = 0
	,@SelectedJobTitle VARCHAR(MAX) = NULL
	,@IsActive BIT = NULL
	,@CompanyID TINYINT = NULL
	,@QuestionBankType QuestionBankType READONLY
	,@QuestionChoicesType QuestionChoicesType READONLY	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0

		IF @QuestionID = 0
			BEGIN	
				
				SELECT QuestionID into #tmpDelete FROM QuestionBank WHERE 
				QuestionID NOT IN (SELECT QuestionID FROM @QuestionBankType WHERE  QuestionID > 0 )
				AND QuestionID = @QuestionID
			
				--UPDATE [dbo].QuestionBank
				--		SET QuestionText = a.QuestionText
				--			,QuestionTypeID = a.QuestionTypeID
				--			,CategoryID = @CategoryID
				--	FROM @QuestionBankType a
				--		WHERE a.QuestionID > 0 
				--		AND a.QuestionID = QuestionBank.QuestionID	
				
				
				INSERT INTO QuestionBank(QuestionText,QuestionTypeID,CategoryID,CompanyID,IsActive)
				SELECT QuestionText,QuestionTypeID,@CategoryID,@CompanyID,@IsActive 				
				FROM @QuestionBankType
				WHERE QuestionID = 0

				SET @ID = IDENT_CURRENT('QuestionBank')

				--END OF QUESTION

				----ANSWER--
				DELETE FROM QuestionChoices WHERE 
				QuestionChoicesID NOT IN (SELECT QuestionChoicesID FROM @QuestionChoicesType)
				AND QuestionID IN(SELECT QuestionID 
									FROM QuestionBank WITH(NOLOCK) 
										WHERE QuestionID = @QuestionID)

				UPDATE [dbo].QuestionChoices
						SET Choice = a.Choice
							,IsRightChoice = a.IsRightChoice							
					FROM @QuestionChoicesType a
						WHERE a.QuestionChoicesID <> 0 
						AND a.QuestionChoicesID = QuestionChoices.QuestionChoicesID

				INSERT INTO QuestionChoices(QuestionID,IsRightChoice,Choice,CompanyID)
				SELECT RT.QuestionID,IsRightChoice,Choice,@CompanyID  
					FROM @QuestionChoicesType ans
					INNER JOIN @QuestionBankType ques
						ON ques.SequenceNumber=ans.SequenceNumber
					INNER JOIN QuestionBank RT WITH(NOLOCK)
						ON RT.QuestionText=ques.QuestionText
					WHERE  ans.QuestionChoicesID = 0
				
				--QUESTION FOR REQ.
				

				--END OF ANSWER

				DELETE FROM QuestionChoices WHERE QuestionID in(SELECT QuestionID FROM #tmpDelete)
								
				DROP TABLE #tmpDelete
			END
		ELSE
			BEGIN				

				UPDATE [dbo].QuestionBank
						SET QuestionText = a.QuestionText
							,QuestionTypeID = a.QuestionTypeID
							,CategoryID = @CategoryID
							,IsActive = @IsActive
					FROM @QuestionBankType a
						WHERE a.QuestionID > 0 
						AND a.QuestionID = QuestionBank.QuestionID


				DELETE FROM QuestionChoices WHERE 
				QuestionChoicesID NOT IN (SELECT QuestionChoicesID FROM @QuestionChoicesType)
				AND QuestionID IN(SELECT QuestionID 
									FROM QuestionBank WITH(NOLOCK) 
										WHERE QuestionID = @QuestionID)

						
				UPDATE [dbo].QuestionChoices
						SET Choice = a.Choice
							,IsRightChoice = a.IsRightChoice							
					FROM @QuestionChoicesType a
						WHERE a.QuestionChoicesID <> 0 
						AND a.QuestionChoicesID = QuestionChoices.QuestionChoicesID
								
				INSERT INTO QuestionChoices(QuestionID,IsRightChoice,Choice,CompanyID)
				SELECT RT.QuestionID,IsRightChoice,Choice,@CompanyID  FROM @QuestionChoicesType ans
					INNER JOIN @QuestionBankType ques
						ON ques.SequenceNumber=ans.SequenceNumber
					INNER JOIN QuestionBank RT WITH(NOLOCK)
						ON RT.QuestionText = ques.QuestionText
					WHERE RT.QuestionID = @QuestionID
						AND ans.QuestionChoicesID = 0

				SET @ID = @QuestionID
			END


			DECLARE @JobTitleIds varchar(max) = null
			DECLARE @tblJobTitleIds TABLE(rowId INT identity,JobTitleId Int)

			IF(@SelectedJobTitle IS NOT NULL OR @SelectedJobTitle <> '')
			BEGIN
				INSERT INTO @tblJobTitleIds(JobTitleId)
    					SELECT Data FROM Split(@SelectedJobTitle, ',')

				Insert Into QuestionJobTitleTxn(QuestionID,JobTitleID,CompanyID)
				SELECT @ID,ids.JobTitleId,@CompanyID 
				FROM @tblJobTitleIds ids
			END
		
		SELECT 0
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

