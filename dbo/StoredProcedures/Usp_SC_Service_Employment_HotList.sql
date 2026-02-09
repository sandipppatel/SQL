
	       
CREATE PROCEDURE [dbo].[Usp_SC_Service_Employment_HotList]      
/*      
 Author  : Shailesh Desai       
 Update date : 08-APR-2025      
 Description : Get the consultants List for Upcoming contract is end 45 days before notification      
  Parameters : Exec [Usp_SC_Service_Employment_HotList]      
*/      
AS      
BEGIN      
 BEGIN TRY    
--  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  -- The # of rows affected ny the different commands    
  -- does not interest the application, so turn NOCOUNT ON    
  SET NOCOUNT ON    
        
      
  DECLARE @SiteUrl VARCHAR(500)='https://sourcepros.uatrangamgroup.com/'    
      
  DECLARE @bodyMsg nvarchar(max)    
  DECLARE @subject nvarchar(max)    
  DECLARE @tableHTML nvarchar(max)    
  DECLARE @Table NVARCHAR(MAX) = ''    
    
  SELECT ROW_NUMBER() OVER (    
   ORDER BY S.SelectionID ASC    
  ) AS 'Rownum'    
  ,RM.RequirementID    
  ,CM.CandidateID    
  ,Concat(CM.FirstName,' ' ,CM.LastName) AS 'CandidateName'    
  ,RM.RequirementCode    
  ,CLM.ClientName--,Hiring manager, Dept Name    
  ,ISNULL(STUFF(    
                                          (    
                                              SELECT CASE    
                                                         WHEN EXISTS    
                                              (    
                                                  SELECT 1    
                                                  FROM DepartmentMaster DM WITH (NOLOCK)    
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID    
                                              )    
                                                         THEN ', '+CHMM.ClientHiringManagerName+' - '+    
                                              (    
                                                  SELECT DM.DepartmentName    
                                                  FROM DepartmentMaster DM WITH (NOLOCK)    
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID    
                                              )    
                                                         ELSE ', '+CHMM.ClientHiringManagerName    
                                                     END    
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''), '--') AS HiringManagers    
   ,ISNULL((    
                 SELECT ISNULL(DepartmentName, '')    
                 FROM DepartmentMaster WITH (NOLOCK)    
                 WHERE DepartmentID = RM.DepartmentID    
             ), '--') AS Department    
  ,JTM.JobTitleText    
  ,ISNULL(CCT.ClientContactName,'--') as VMSManager    
  ,ISNULL(ACname.DisplayUserName,'--') as AccountManagerName    
  ,ISNULL(TLname.DisplayUserName,'--') as TeamLead    
  ,EPSM.EmploymentProjectStatusText as 'Status'    
  ,CONVERT(VARCHAR(10),Emp.EmploymentStartDate ,101)as StartDate    
  ,ISNULL(CONVERT(VARCHAR(10),a.EmploymentExpectedEndDate,101),'--') as EmploymentExpectedEndDate    
  ,Concat(VV.CityName, ', ',VV.StateName) AS [Location] -- Added by Nipul on 06/24/2019    
  INTO #tmp     
  FROM Selection S WITH(NOLOCK)    
   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID    
   INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID    
   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID= S.RequirementID    
   INNER JOIN ClientMaster ClM WITH(NOLOCK) ON CLM.ClientID= RM.ClientID    
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID    
   LEFT OUTER JOIN RequirementVMSManager RVM  WITH(NOLOCK)  on RVM.RequirementID=RM.RequirementID    
   LEFT OUTER JOIN ClientContactTxn CCT  WITH(NOLOCK) on CCT.ClientContactTxnID=RVM.ClientContactTxnID    
   LEFT OUTER JOIN RequirementUserTxn RUT  WITH(NOLOCK)  on RUT.RequirementID=RM.RequirementID    
   LEFT OUTER JOIN UserMaster ACname  WITH(NOLOCK)  on ACname.UserID=RUT.AccountManager    
   LEFT OUTER JOIN UserMaster TLname  WITH(NOLOCK)  on TLname.UserID=RUT.TeamLead    
   INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID    
   INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID    
   INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID    
   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID    
       
   /* start - Added by Nipul on 06/24/2019 to add candidate location */    
   LEFT JOIN CandidateContactTxn CACT WITH(NOLOCK) ON CACT.CandidateID = CM.CandidateID    
   LEFT JOIN Beta_vw_AddressDetail VV ON VV.AddressID = CACT.AddressID    
   /* end - Added by Nipul on 06/24/2019 to add candidate location */    
    
   INNER JOIN EmploymentProjectStatusDetail  EWCL     
    WITH(NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID    
   INNER JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK) ON     
     EPSM.EmploymentProjectStatusMasterID=EWCL.EmploymentProjectStatusMasterID     
   LEFT OUTER JOIN (    
     SELECT EmploymentOATXNID,EmploymentExpectedEndDate,    
     RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank    
     FROM EmploymentEnd      
     ) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND destrank=1    
  WHERE EWCL.EmploymentProjectStatusMasterID in (1,12)    
   AND a.EmploymentExpectedEndDate>=DATEADD(day,DATEDIFF(day,0,GETDATE()),0)    
   AND  a.EmploymentExpectedEndDate<=DATEADD(wk,DATEDIFF(wk,0,GETDATE()),45)   
   AND RM.CompanyID = 14  
   ORDER BY CAST(a.EmploymentExpectedEndDate as DATE)    
    
   IF (SELECT COUNT(0) FROM #tmp)>=1    
  BEGIN    
   SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +    
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Requirement/Details/'+ltrim(rtrim(str(RequirementID)))+'">' + RequirementCode+ '<a></td>' +    
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ ClientName+ '</td>' +    
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ HiringManagers+ '</td>' +    
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ Department+ '</td>' +    
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ JobTitleText + '</td>' +    
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/CandidateMaster/CandidateView/'+ltrim(rtrim(str(CandidateID)))+'">'+ CandidateName+ '</td>' +        
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ StartDate + '</td>' +    
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ EmploymentExpectedEndDate + '</td>' +    
    '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ Location + '</td>' +    
    '</tr>'    
   FROM #tmp    
       
   SET @tableHTML =    
    N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +    
    N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Requirement Code</th>    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Client Name</th>    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Hiring Managers</th>    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Department</th>    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Job Title</th>    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Consultants</th>    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Start Date</th>    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">End Date</th>    
    <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Location</th>     
    </tr>' + @Table + N'</table>'    
        
   SELECT @tableHTML as html    
  END    
      
  DROP TABLE #tmp    
      
  SET NOCOUNT OFF    
 END TRY    
BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

