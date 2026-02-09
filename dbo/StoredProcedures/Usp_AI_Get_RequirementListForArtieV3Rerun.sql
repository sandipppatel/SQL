

CREATE PROCEDURE [Usp_AI_Get_RequirementListForArtieV3Rerun]  
-- =============================================  
-- Author  : Sandip Patel  
-- Create date : 09-19-2024  
-- Description : Get List of requirements those status are Open, On-Hold and Pipeline. Rerun RT assess less than 10 candidates
-- Parameters : Exec [Usp_AI_Get_RequirementListForArtieV3]  
-- ============================================= 
@MaxAssessedCandidates INT  = 100
AS  
BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
    
;with Reql as (  
   SELECT TOP 1000 RM.RequirementID  
      FROM  DBO.RequirementMaster RM WITH (NOLOCK)    
                INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID  
                LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID  
                LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager  
                LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead  
                LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID  
                LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
        LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID  
                LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID  
                LEFT OUTER JOIN MSPMaster msp With(NOLOCK) on msp.MSPMasterid = cm.MSPMasterid   
    LEFT OUTER JOIN CategoryMaster CAT With(NOLOCK) on CAT.CategoryId = RM.CategoryId  
    LEFT OUTER JOIN ClubMaster Club With(NOLOCK) on CAT.Clubid = Club.Clubid  
    LEFT OUTER JOIN CountryMaster cnt With(NOLOCK) on cnt.Countryid = rm.Countryid   
    WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast(DateAdd(DAY, -15, Getdate()) as date)   
      AND (SM.StatusID in (1,2,6,10,11,13,14 ))
      --AND ((IsTLApproved = 1)  OR (CM.ClientID = 355 and (IsTLApproved is null OR IsTLApproved = 0) ))
	  AND (IsTLApproved = 1)  --- and CM.ClientID = 355 ) and RM.RequirementID  = 120865
      AND RM.RequirementJobDescription is not null  
	  --AND NOT EXISTS(Select 1 from Vw_Submission vw with(NOLOCK) Where vw.[RequirementID] = RM.RequirementID and vw.SubmissionStatus = 2)
      AND Exists(select 1 from [AIDataLake].[dbo].[RequirementsMetaData] aI with(NOLOCK) where aI.[RequirementID] = RM.RequirementID)  
      AND (select Count(1) from TalentArbor.[dbo].ResumeMatch rmd with(NOLOCK) where rmd.[RequirementID] = RM.RequirementID and Source = 'R') <= @MaxAssessedCandidates
	  AND (
			CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast(DateAdd(DAY, -5, Getdate()) as date)
				OR
			(CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  < cast(DateAdd(DAY, -5, Getdate()) as date) 
			AND 
			NOT Exists(select 1 from TalentArbor.[dbo].RequirementAttemptDetail rmd1 with(NOLOCK) 
				where rmd1.[RequirementID] = RM.RequirementID and AttemptCount >= 15)
				)
		)


    )  

    Select top 50 RequirementID from Reql  
      ORDER by RequirementID DESC  

    END TRY  
    BEGIN CATCH  
        EXEC dbo.Usperrorhandling;  
    END CATCH;  
END;

GO

