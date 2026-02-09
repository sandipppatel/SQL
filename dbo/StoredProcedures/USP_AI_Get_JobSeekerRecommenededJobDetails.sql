

CREATE PROCEDURE [dbo].[USP_AI_Get_JobSeekerRecommenededJobDetails]                
/*                          
 =============================================================           
Author       : Sunil Jadhav                          
Created date : 29th Dec 2025                          
Description  : Get requirement details                                             
Parameter  : EXEC [USP_AI_Get_JobSeekerRecommenededJobDetails] @RequirementID=2889804,@SourceID=1--TA ,2--DE Job                           
----------------------------              
Changes History                          
Date        User          Description                                   
============================================= 
*/  
--DECLARE                 
@RequirementID       INT = 0,                    
@SourceID           INT = 0   
AS                
BEGIN                
 BEGIN TRY                              
  SET NOCOUNT ON;   
  
IF @SourceID = 1  
BEGIN
    SELECT DISTINCT         
        JT.JobTitleText       
        ,ISNULL(JobDesc.Summary, RM.RequirementJobDescription) AS RequirementJobDescription                       
          ,CAT.CategoryName                
       ,JTM.JobTypeText                
       ,OTM.DisplayCaption RemoteOptionType                   
       ,RM.RequirementID             
       ,DM.DepartmentName                
       ,CM.ClientName                   
        ,[Location] =        
            COALESCE(CMM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + ISNULL(ZCM.zipcode, '')                 
       ,RM.CreatedDate                           
       ,CM.ClientID                           
       , SM.StateShortName            
       , CMM.CityName   
	    ,RR.BillRateFromClient                        
        ,RR.PayRateToCandidate 	
    FROM  RequirementMaster RM WITH (NOLOCK)   
		LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID                        
		LEFT OUTER JOIN PayRateTypeMaster PRT WITH (NOLOCK) ON PRT.PayRateTypeID = RR.PayRateTypeID
        LEFT JOIN JobTitleMaster JT WITH (NOLOCK) ON JT.JobTitleID = RM.JobTitleID                
        LEFT JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID                 
        LEFT JOIN SingleSelection ss WITH (NOLOCK) ON ss.SelectionID = S.SelectionID                
        LEFT JOIN ActionMaster A WITH (NOLOCK) ON A.ActionID = ss.ActionID                
        LEFT JOIN JobTypeMaster JTM WITH (NOLOCK) ON JTM.JobTypeID = RM.JobTypeID                
        LEFT JOIN RemoteOptionTypeMaster OTM WITH (NOLOCK) ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID                
        LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID                
        LEFT JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                
        LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID                
        LEFT JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                
        LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                
        LEFT OUTER JOIN CityMaster CMM WITH (NOLOCK) ON ZCM.CityID = CMM.CityID                
        LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON CMM.StateID = SM.StateID                
        LEFT OUTER JOIN CountryMaster COM WITH (NOLOCK) ON AM.CountryID = COM.CountryID                
        LEFT JOIN CategoryMaster CAT WITH (NOLOCK) ON RM.CategoryID = CAT.CategoryID        
        LEFT JOIN LinkedServerMaster Lnk WITH (NOLOCK) ON Lnk.CompanyID = RM.CompanyID        
        OUTER APPLY(Select  Summary from AIDatalake.dbo.RequirementsMetaData RMD WITH (NOLOCK)           
                WHERE RMD.RequirementID = RM.RequirementID           
            )JobDesc                
       WHERE RM.RequirementID=@RequirementID      
 END
 ELSE IF @SourceID=2
 BEGIN
 SELECT         
        JC.JobTitle AS  JobTitleText         
        ,(JC.JobDescription) AS RequirementJobDescription                            
       ,NULL AS CategoryName                
       ,NULL AS JobTypeText                
       ,NULL AS  RemoteOptionType                   
       ,JC.JobCollectionID AS  RequirementID            
       ,NULL AS DepartmentName                
       ,JC.Client AS  ClientName                         
       --,vw_Add.BaseAddress AS Location         
        ,[Location] =              
            COALESCE(JC.CityName + ', ', '') + COALESCE(JC.StateShortName + ' ', '') + ISNULL(JC.zipcode, '')         
       ,JC.JobScrapedDate AS  CreatedDate                            
       ,JC.JobScrapingCompanyID AS  ClientID                            
       ,JC.StateShortName  as StateShortName             
       ,JC.CityName AS CityName    
	   ,NULL AS BillRateFromClient                        
       ,NULL AS PayRateToCandidate 	
    FROM  JobCollection JC  WITH (NOLOCK)                 
       WHERE JC.JobCollectionID=@RequirementID         
   
 END
       
          
 END TRY                
 BEGIN CATCH                
  EXEC uspErrorHandling;                
 END CATCH;                
END;

GO

