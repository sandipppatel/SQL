
CREATE PROCEDURE [dbo].[Beta_USP_Service_30_60_90DayHireConsultantSurvey]              
/*              
 Author      : Sandip PAtel          
 Created date: 23-Jun-2025        
 Description : 30 60 90 Day Hire Consultant Survey Email Sent         
 Parameters  : EXEC [dbo].[Beta_USP_Service_30_60_90DayHireConsultantSurvey]         
Update History :-              
------------------------------------------------------------------------------------------------              
SrNo.  UpdatedDate                  UpdatedBy                     Description    
1      16 oct 2025                 Sunil Jadhav                 CAB ID 11759 --
*/        
AS              
     BEGIN        
  SET NOCOUNT OFF;        
        BEGIN TRY              
 
 
  ;WITH RankedSurvey AS (        
    SELECT    DISTINCT         
    ----SQM.CompanyID             
    ----,    	
    CONCAT(CM.FirstName, ' ', CM.LastName) AS CandidateName         
    ,CM.Email AS CandidateEmail        
    ,CLM.ClientName        
    ,CHM.ClientHiringManagerName        
    ,CHM.Email AS HiringManagerEmail        
    ----,MS.VendorName          
     ,VendorName = (Select Stuff((SELECT ', ' + CCT.ClientContactName from RequirementVMSManager RV WITH(NOLOCK)         
       INNER JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RV.ClientContactTxnID        
       Where RV.RequirementID = RM.RequirementID for XML PATH('')),1,1,''))        
    ,SSM.SectionName                 
    ,SQM.QuestionText         
    ,SAM.AnswerText        
      ,SRT.SurveyQuestionMasterId          
     ,SRT.SurveyAnswerMasterId                
    ,SIT.SurveyInputTypeName              
   ---- ,SM.SurveyMasterId              
    ,SRT.OtherResponse AS RepliedWithOtherText              
    ----,SRT.SurveyAnswerMasterId AS SurveyAnswerMasterIds         
    ,SR.StartDateUtc        
    ,SR.EndDateUtc                  
    FROM dbo.SurveyQuestionMaster SQM WITH(NOLOCK)               
    INNER JOIN SurveySectionMaster SSM WITH(NOLOCK) ON SQM.SurveySectionMasterId = SSM.SurveySectionMasterId              
    LEFT JOIN dbo.SurveyAnswerMaster SAM WITH(NOLOCK) ON SAM.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID                 
    INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK) ON SIT.SurveyInputTypeID = SQM.SurveyInputTypeID              
    INNER JOIN SurveyMaster SM WITH(NOLOCK) ON SM.SurveyMasterId = SSM.SurveyMasterID                
    INNER JOIN SurveyTypeMaster STM WITH(NOLOCK) ON SM.SurveyTypeMasterId = STM.SurveyTypeMasterId               
    INNER JOIN SurveyResponse SR WITH(NOLOCK) ON SR.SurveyMasterID = SM.SurveyMasterId              
    INNER JOIN SurveySelectionTxn SST WITH(NOLOCK) ON SR.SurveyResponseId = SST.SurveyResponseId        
    INNER JOIN Selection S WITH(NOLOCK) ON SST.SelectionID = S.SelectionID        
    ----LEFT JOIN (        
    ----SELECT DISTINCT SelectionID, VendorName, MS.MultipleSelectionID        
    ----FROM MultipleSelection MS WITH(NOLOCK)         
    ----INNER JOIN ProspectiveTxn PT WITH(NOLOCK) ON MS.MultipleSelectionID = PT.MultipleSelectionID        
    ----INNER JOIN ProspectiveVendor PV WITH(NOLOCK) ON PT.ProspectiveID = PV.ProspectiveID        
    ----INNER JOIN VendorMaster VM WITH(NOLOCK) ON VM.VendorID = PV.VendorID        
    ----) MS ON S.SelectionID = MS.SelectionID        
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID        
    INNER JOIN RequirementHiringManagerTxn RHM WITH(NOLOCK) ON RM.RequirementID = RHM.RequirementID        
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID = CLM.ClientID        
    INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON RHM.ClientHiringManagerID = CHM.ClientHiringManagerID        
    INNER JOIN CandidateMaster CM WITH(NOLOCK) ON S.CandidateID = CM.CandidateID         
    INNER JOIN SurveyResponseTxn SRT WITH(NOLOCK)        
     ON SRT.SurveyResponseId = SR.SurveyResponseId         
           AND SRT.SurveyAnswerMasterID = SAM.SurveyAnswerMasterID                
    WHERE SQM.CompanyID = 1               
   AND stm.SurveyTypeMasterId IN( 13,14,15)                        
   AND sm.SurveyMasterId IN(18,19,20)                    
   AND SAM.SurveyAnswerMasterID IS NOT NULL         
       AND CAST(SR.StartDateUTC AS DATE) between DATEADD(DAY, 1, EOMONTH(DATEADD(month, -2 , getdate())))
				AND EOMONTH(DATEADD(month, -1 , getdate()))       
      ------AND CAST(SR.StartDateUTC AS DATE) between  CAST('2025-01-01' as date) and CAST('2025-01-31' as date)        
        
  )        
        
  SELECT * INTO #RankedSurvey FROM RankedSurvey  
  
IF EXISTS (SELECT 1 FROM #RankedSurvey)  
BEGIN  
    SELECT * FROM #RankedSurvey;  
END  
        ELSE  
        BEGIN  
            SELECT  
                NULL AS CandidateName,  
                NULL AS CandidateEmail,  
                NULL AS ClientName,  
                NULL AS ClientHiringManagerName,  
                NULL AS HiringManagerEmail,  
                NULL AS VendorName,  
                NULL AS SectionName,  
                NULL AS QuestionText,  
                NULL AS AnswerText,  
                NULL AS SurveyInputTypeName,  
                NULL AS RepliedWithOtherText,  
                NULL AS StartDateUtc,  
                NULL AS EndDateUtc 
             				
        END  

IF OBJECT_ID('tempdb..#RankedSurvey') IS NOT NULL
BEGIN
    DROP TABLE #RankedSurvey;
END

    END TRY  
    BEGIN CATCH  
             
   EXEC uspErrorHandling;              
  END CATCH;              
END;

GO

