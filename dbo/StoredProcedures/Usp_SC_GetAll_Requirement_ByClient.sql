
CREATE PROCEDURE [Usp_SC_GetAll_Requirement_ByClient]
--=================================================
-- Author		: Haresh Kyada
-- Created On	: 26 AUG2022
-- Description	: Get All Job By client for Dropdown bind
--=================================================
@ClientID INT=NULL
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
            
			DECLARE @SPClientID INT=0
			SELECT @SPClientID=@ClientID-- FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID

			SELECT distinct RM.RequirementCode,RM.RequirementID
			FROM Selection S WITH(NOLOCK)
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=S.RequirementID
			WHERE RM.ClientID=@SPClientID AND  RM.CompanyID=14
			
			UNION ALL
			
			SELECT distinct RM.RequirementCode,RM.RequirementID
			FROM ResumeMatch RMatch WITH(NOLOCK)
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=RMatch.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=RMatch.RequirementID
			INNER JOIN JobTypeMaster JType WITH(NOLOCK)
				ON JType.JobTypeID=RM.JobTypeID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
				ON JTM.JobTitleID=RM.JobTitleID
			WHERE RM.ClientID=@SPClientID AND RM.CompanyID=14
			AND RMatch.CandidateID NOT IN(SELECT CandidateID 
				FROM Selection S WITH(NOLOCK)
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=s.RequirementID
			WHERE RM.ClientID=@SPClientID )
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

