
CREATE PROCEDURE [dbo].[Usp_AI_Get_RequirementVerified]  
-- =============================================  
-- Author  : Sunil Jadhav  
-- Create date : 14-05-2025  
-- Description : Get requirement those status are Open, On-Hold and Pipeline Is TK Approved and dose not exists in AidataLake    
-- Parameters : Exec [Usp_AI_Get_RequirementVerified] @RequirementID=125529,@SourceID=1  
-- =============================================  
--Change History 
--1        Sunil Jadhav      01 sept 2025       Added DE Requirement Verified check 
-- ============================================= 
--DECLARE   
@RequirementID INT  = 0 ,  
@SourceID      INT  = 1  
AS  
 BEGIN     
     BEGIN TRY  
            SET NOCOUNT ON;  
  
   DECLARE @CompanyID INT =(SeLECT CASE WHEN @SourceID =1 THEN 1  
                                        WHEN @SourceID =2 THEN 14 ELSE 1 END )  
    
 IF  @SourceID <>3
 BEGIN
  SELECT Top 1 CASE WHEN X.MSG ='PROCESS' THEN 1   
              WHEN x.MSG <>'PROCESS' THEN 0 ELSE 0 END AS Flag,  
                    CASE WHEN COUNT(DISTINCT X.MSG) > 1 THEN 'Failed_due_to_TL_Not_Approved'  
                     ELSE MAX(X.MSG)  END AS Massage    
    FROM   
        ( SELECT  RM.RequirementID,   
      CASE WHEN  IsTLApproved = 1 THEN 'PROCESS' ELSE 'Failed_due_to_TL_Not_Approved' END  AS MSG         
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
    WHERE RM.RequirementID=@RequirementID  AND RM.CompanyID=@CompanyID  
      
   UNION  ALL  
     
    SELECT  RM.RequirementID ,  
      CASE WHEN NoT Exists(select 1 from [AIDataLake].[dbo].[RequirementsMetaData] aI with(NOLOCK)  
                                     where aI.[RequirementID] = @RequirementID AND SourceID=@SourceID)  
      THEN 'PROCESS'   ELSE  'Failed_due_to_Already_Parsed' END AS MSG   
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
    WHERE RM.RequirementID=@RequirementID  AND RM.CompanyID=@CompanyID  
       
     )x  
      GROUP By MSG  
 END
 ELSE IF  @SourceID = 3
 BEGIN 
 
 IF EXISTS (SELECT 1 FROM AIDataLake.DBO.RequirementsMetaData With(NOLOCK)
           WHERE RequirementID=@RequirementID AND SourceID = @SourceID)
BEGIN 
	   SELECT 0 AS RequirementID ,'Requirement_Present_In_MetaData' AS MSG
 END 
 ELSE 
       SELECT 1 AS RequirementID ,'Proced_To_Parse' AS MSG
 END 
    
  
    
  END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

