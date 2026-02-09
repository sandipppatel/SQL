

CREATE PROCEDURE [dbo].[Usp_AI_Get_RequirementList]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 06-03-2024
-- Description	: Get List of requirements those status are Open, On-Hold and Pipeline. 
-- Parameters	: Exec [Usp_AI_Get_RequirementList] 
-- ============================================= 
--Change History  
-- Sr.No      Name              DAte           Change 
--1      Sunil Jadhav       06 Aug 2025    Added Is Not Exits in AidataLake for SourceID 1,2
-- =============================================  
AS
 BEGIN   
         BEGIN TRY
            SET NOCOUNT ON;
			SELECT    RM.RequirementID, RequirementCode,
			CASE WHEN RM.CompanyID =1 THEN 1 
			WHEN RM.CompanyID =14 THEN 2 ELSE 1 END AS SourceID 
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
				WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast(DateAdd(year, -1, Getdate()) as date) 
				 	 AND SM.StatusID in (1,2,10)
					 AND (IsTLApproved = 1)
					 AND RM.RequirementJobDescription is not null
					 AND RM.CreatedDate >= GETDATE() - 15
					 AND NOT Exists(select 1 from [AIDataLake].[dbo].[RequirementsMetaData] aI with(NOLOCK) 
					                         where aI.[RequirementID] = RM.RequirementID AND SourceID in (1,2) )
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

