CREATE PROCEDURE [Beta_usp_Move_Candidate_On_RequiremntStatusChanged]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/04/2020
-- Description	: When requirement is closed ,on hold and reject then cadidate from  
-- submisison ,shortlist and interview to rejection
-- =============================================
	@RequirementID INT=0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ROW_NUMBER() OVER(ORDER BY S.SelectionID ASC)RowNum 
			,S.SelectionID
			,CandidateID
			,PriorityID
			,S.RequirementID
			,SelectionDate
			,S.CompanyID
			,SingleSelectionID
			,ActionID
			,stxn.StatusName
		INTO #tmp FROM Selection S WITH(NOLOCK)
		INNER JOIN SingleSelection SS WITH(NOLOCK)
			ON ss.SelectionID=S.SelectionID 
		INNER JOIN RequirementMaster rm WITH (NOLOCK)
			ON rm.RequirementID = s.RequirementID
		LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) 
			ON rstxn.RequirementID = rm.RequirementID
		LEFT JOIN StatusMaster stxn WITH (NOLOCK) ON rstxn.StatusID = stxn.StatusID
		WHERE ss.actionID IN(3,4,5)--Submisison,Shortlisted And Interview
		AND s.RequirementID=@RequirementID


		DECLARE @ActionID INT=9--Rejection
		DECLARE @UserID INT=55 --auto Generated
		DECLARE @Min INT =1
		DECLARE @Max INT=0
		SELECT @Max=MAX(RowNum) FROM #Tmp
		WHILE(@Min<=@Max)
			BEGIN
				INSERT INTO MultipleSelection(ActionTaken,ActionTakenDate,UserID,SelectionID,CreationDate,CompanyID)
				SELECT @ActionID,GETDATE(),@UserID,SelectionID,GETDATE(),CompanyID
				FROM #Tmp where RowNum=@min
		
				DECLARE @MultipleSelectionID INT=0;
				SET @MultipleSelectionID = IDENT_CURRENT('MultipleSelection');
				IF(@MultipleSelectionID>0)
					BEGIN
						INSERT INTO [dbo].[RejectedMaster](RejectedComment,RejectedFromAction,MultipleSelectionID,ReasonID,CompanyID)
						SELECT StatusName,@ActionID,@MultipleSelectionID,NULL,CompanyID
						FROM #Tmp WHERE RowNum=@min 

						Update SingleSelection SET ActionID=@ActionID 
						WHERE SingleSelectionID 
							IN(Select SingleSelectionID FROM #tmp WHERE RowNum=@min )

					END
				SET @Min=@Min+1
			END
		DROP TABLE #tmp

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

