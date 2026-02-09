
CREATE PROCEDURE [dbo].[Usp_AI_Get_RequirementAssessedListForArtieV3_Noused]  
-- =============================================  
-- Author      : Sunil Jadhav  
-- Create date : 22-08-2024  
-- Description : Get List of requirements Assessed candidates those status are Open, On-Hold and Pipeline.   
-- Parameters : Exec [Usp_AI_Get_RequirementAssessedListForArtieV3]  
-- =============================================  
AS  
BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
    
;with Reql as (  
   SELECT TOP 100 RM.RequirementID  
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
      AND SM.StatusID in (1)  
      AND (IsTLApproved = 1)  
      AND RM.RequirementJobDescription is not null  
      AND Exists(select 1 from [AIDataLake].[dbo].[RequirementsMetaData] aI with(NOLOCK) where aI.[RequirementID] = RM.RequirementID)  
      AND NOT Exists(select 1 from SourcePros.[dbo].ResumeMatch rmd with(NOLOCK) where rmd.[RequirementID] = RM.RequirementID AND [source]= 'RA')  
      AND NOT Exists(select 1 from SourcePros.[dbo].RequirementAttemptDetail rmd1 with(NOLOCK) 
				where rmd1.[RequirementID] = RM.RequirementID and AttemptCount >= 10)  
    )  

    Select top 10 RequirementID from Reql  
      ORDER by RequirementID DESC  

    END TRY  
    BEGIN CATCH  
        EXEC dbo.Usperrorhandling;  
    END CATCH;  
END;

GO

