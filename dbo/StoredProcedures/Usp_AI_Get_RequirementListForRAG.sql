

CREATE PROCEDURE [dbo].[Usp_AI_Get_RequirementListForRAG]      
-- =============================================      
-- Author  : Sandip Patel      
-- Create date : 06-03-2024      
-- Description : Get List of requirements those status are Open     
-- Parameters : Exec dbo.[Usp_AI_Get_RequirementListForRAG]     
-- =============================================   
--Change History  
-- Sr.No      Name              DAte           Change  
--1)      Suni Jadhav         24 Sept 2025      Removed Artie Log Chcek for the result set 
-- =============================================   
AS      
BEGIN      
         BEGIN TRY      
             SET NOCOUNT ON;      
  
;with Reql as (      
   SELECT TOP 100 RM.RequirementID ,RM.CompanyID     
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
   WHERE --CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast(DateAdd(DAY, -15, Getdate()) as date)        AND 
	  SM.StatusID in (1)      
      AND (IsTLApproved = 1)      
      AND RM.RequirementJobDescription is not null      
      AND Exists(select 1 from [AIDataLake].[dbo].[RequirementsMetaData] aI with(NOLOCK) where aI.[RequirementID] = RM.RequirementID AND SourceID in (1,2)  )      
      AND NOT Exists(SELECT 1 FROM [dbo].ResumeMatchRagLog rmd WITH(NOLOCK) WHERE rmd.[RequirementID] = RM.RequirementID )      
	  AND Not Exists(SELECT 1 FROM VW_Submission sub WITH(NOLOCK) WHERE sub.RequirementID =  rm.RequirementID
							AND Sub.SubmissionStatus = 2 )   
    )       
    Select top 100 RequirementID ,  
		 CASE WHEN CompanyID = 1 Then 1  
		 WHEN CompanyID =14 Then 2 ELSE 0 END AS SourceID   
		 from Reql AS R  
		 --WHERE  NOT EXISTS (SELECT 1 
   --                              FROM AIDataLake.Dbo.ArtieLog A WITH (NOLOCK)
   --                              WHERE R.RequirementID = A.RequirementID
   --                          )
   --                       OR EXISTS (
   --                              SELECT Top 1 A.RequirementID
   --                              FROM AIDataLake.Dbo.ArtieLog A WITH (NOLOCK)
   --                              WHERE R.RequirementID = A.RequirementID
   --                                AND A.CreatedDate < DATEADD(HOUR, -1, GETDATE())
			--					   ORDER BY  ArtieLogID DESC
   --                          )
      ORDER by RequirementID DESC      
  

    END TRY      
    BEGIN CATCH      
        EXEC dbo.Usperrorhandling;      
    END CATCH;      
END;

GO

