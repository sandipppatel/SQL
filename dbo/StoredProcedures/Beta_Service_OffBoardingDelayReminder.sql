CREATE PROCEDURE [Beta_Service_OffBoardingDelayReminder]   
--===============================================  
-- Author  : Sweta Rana  
-- Created date   :  23-1-2020  
-- Description : Notification to Onboarding Executive if OffBoarding process not started within 5 days   
-- Parameters : EXEC [Beta_Service_OffBoardingDelayReminder]  
--===============================================  
  
AS  
     BEGIN  
         BEGIN TRY  
             --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
             DECLARE @CompanyID TINYINT = 1  
     DECLARE @NumberOfDaysPassed INT = 5  
    DECLARE @tableHTML nvarchar(max)  
    DECLARE @Table NVARCHAR(MAX) = ''  
    DECLARE @SiteUrl VARCHAR(500)  
    SELECT @SiteUrl=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='TalentArbor.SiteUrl'  
  
             
    IF OBJECT_ID('tempdb..#FinalRecordList') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #FinalRecordList;  
                 END;  
  
    SELECT DISTINCT CM.CandidateID,   
    CM.CandidateName as Consultant,  
     RM.RequirementID,  
     RM.RequirementCode as JobCode,   
     ISNULL(CONVERT(VARCHAR(10),CTR.ActualAssignmentEndDate,101),'--') as ActualAssignmentEndDate,  
     UM.DisplayUserName as ExecutiveName,  
     UM.UserID as ExecutiveID,  
     JTM.JobTitleText as JobTitle,  
     ISNULL(CONVERT(VARCHAR(10),CTR.CreatedDate,101),'--') as CreatedDate,  
     DaysPassed=((DATEDIFF(dd, CONVERT( VARCHAR, CTR.CreatedDate, 110), CONVERT(VARCHAR, GETDATE(), 110)) + 1)-(DATEDIFF(wk, CONVERT(VARCHAR, CTR.CreatedDate, 110), CONVERT(VARCHAR, GETDATE(), 110)) * 2)-(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, CTR.CreatedDate, 110)) = 'Sunday'THEN 1 ELSE 0  END)-(CASE  WHEN DATENAME(dw, CONVERT(VARCHAR, GETDATE(), 110)) = 'Saturday'  THEN 1  ELSE 0 END))  
    INTO #FinalRecordList  
    FROM ContractorTerminationRequest CTR WITH(NOLOCK)  
    LEFT JOIN EmploymentOfferAcceptedTXN EOAT  WITH(NOLOCK) ON CTR.EmploymentOATXNID=EOAT.EmploymentOATXNID  
    LEFT JOIN OfferAcceptedTXN OAT  WITH(NOLOCK) ON EOAT.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID  
    LEFT JOIN OfferAcceptedMaster OAM  WITH(NOLOCK) ON OAT.OfferAcceptedID=OAM.OfferAcceptedID  
    LEFT JOIN MultipleSelection MS  WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID  
    LEFT JOIN Selection S  WITH(NOLOCK) ON MS.SelectionID=S.SelectionID  
    LEFT JOIN vw_CandidateBasicDetail CM  WITH(NOLOCK) ON S.CandidateID=CM.CandidateID  
    LEFT JOIN RequirementMaster RM  WITH(NOLOCK) ON S.RequirementID = RM.RequirementID  
    LEFT JOIN JobTitleMaster JTM  WITH(NOLOCK)  ON RM.JobTitleID=JTM.JobTitleID  
    LEFT JOIN UserMaster UM  WITH(NOLOCK)  ON CTR.CreatedBy=UM.UserID  
    LEFT JOIN OffBoardingChecklistTxn OBCT ON CTR.ContractorTerminationRequestID=OBCT.ContractorTerminationRequestID  
    WHERE OBCT.IsChecklistApproved = 0  
    AND   
    ((DATEDIFF(dd, CONVERT( VARCHAR, CTR.CreatedDate, 110), CONVERT(VARCHAR, GETDATE(), 110)) + 1)-(DATEDIFF(wk, CONVERT(VARCHAR, CTR.CreatedDate, 110), CONVERT(VARCHAR, GETDATE(), 110)) * 2)-(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, CTR.CreatedDate, 110))
 = 'Sunday'THEN 1 ELSE 0  END)-(CASE  WHEN DATENAME(dw, CONVERT(VARCHAR, GETDATE(), 110)) = 'Saturday'  THEN 1  ELSE 0 END)) > @NumberOfDaysPassed  
                 AND CTR.CompanyID=@CompanyID  
     AND RM.ClientID<>110  
       
                                                                                                                                                                                                                                    
              IF (SELECT COUNT(0) FROM #FinalRecordList)>0  
    BEGIN  
   SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +  
     '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'TalentManagement/Candidate/Details/'+ltrim(rtrim(str(CandidateID)))+'">'+ Consultant+ '</td>' +      
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'TalentManagement/Requirement/Details/'+ltrim(rtrim(str(RequirementID)))+'">' + JobCode+ '<a></td>' +  
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ JobTitle + '</td>' +  
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">'+ ExecutiveName+ '</td>' +  
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; text-align: center;">'+ ISNULL(CAST(ActualAssignmentEndDate as varchar),'--') + '</td>' +  
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; text-align: center;">'+ ISNULL(CAST(CreatedDate as varchar),'--') + '</td>' +  
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center; ">'+ ISNULL(CAST(DaysPassed as varchar),'0') + '</td>' +  
    '</tr>'  
   FROM #FinalRecordList order by ExecutiveName ASC   
     
   SET @tableHTML =  
    N'<table border="1" align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +  
    N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">  
        <th style="width: 110px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Consultants</th>  
    <th style="width: 100px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Requirement Code</th>  
    <th style="width: 160px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Job Title</th>  
        <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Offboarding Requested By</th>  
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Assignment End Date</th>  
        <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Contractor Termination Request Date</th>  
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">No. of days Pending</th>   
    </tr>' + @Table + N'</table>'  
  END  
  
  SELECT @tableHTML as html  
  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

