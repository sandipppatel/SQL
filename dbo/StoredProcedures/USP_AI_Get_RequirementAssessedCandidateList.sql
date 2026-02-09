CREATE PROCEDURE [USP_AI_Get_RequirementAssessedCandidateList]
-- =============================================
-- Author      : Sunil Jadhav
-- Create date : 22-08-2024
-- Description : Get candidate list of open Requirement assessed stage 
-- exec dbo.[USP_AI_Get_RequirementAssessedCandidateList]
-- ==============================================
--DECLARE
AS

BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		IF OBJECT_ID('tempdb..#CandiList')Is not null
		BEGIN
			DROP Table #CandiList
		END

        Select 
		top 100 Cm.CandidateID,S.RequirementID,S.SelectionID,CR.ResumeID,RST.StatusID		
		INTO #CandiList
        from CandidateMaster CM WIth (NOLOCK)
		INNER JOIN candidateResume CR WIth (NOLOCK)ON CM.CandidateID=CR.CandidateID
		Inner JOIN DisplayCandidateResume DCR WIth (NOLOCK) ON CM.CandidateID=DCR.CandidateID
		INNER JOIN Selection S WITH(NOLOCK) ON S.CandidateID=Cm.CandidateID	
        INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID=SS.SelectionID AND ActionID=1
        --INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID=MS.SelectionID AND ActionTaken=1
        --INNER JOIN Requirementmaster RM WITH(NOLOCK) ON S.RequirementID=RM.RequirementID
        INNER JOIN requirementStatusTXN RST WITH(NOLOCK) ON S.RequirementID=RST.RequirementID AND StatusID=1
        WHERE  
			NOT Exists (SELECT 1 From AIDataLake.DBO.CandidateInformationMetaData CI WIth (NOLOCK) WHERE Cm.CandidateID = CI.CandidateID AND SourceID=1)
			AND NOT Exists (SELECT 1 From DBO.CandidateResumeAIParsedTxn PA WIth (NOLOCK) WHERE PA.CandidateID = CM.CandidateID)
            AND (DCR.HTMLResumeContent IS NOT NULL and  DCR.HTMLResumeContent <>'') 
            AND Cm.ProfileUpdatedOn >= DATEADD(year, -1, GETDATE())
            ORDER By Cm.ProfileUpdatedOn DESC

			Insert into DBO.CandidateResumeAIParsedTxn(CandidateID, IsUsedAI3)
			Select CandidateID, 1  from #CandiList

			Select CandidateID ,ResumeID,RequirementID from #CandiList

			DROP TABLE #CandiList

		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

