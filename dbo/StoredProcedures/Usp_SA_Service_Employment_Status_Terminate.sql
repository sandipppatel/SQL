
  
  
  
CREATE PROCEDURE [dbo].[Usp_SA_Service_Employment_Status_Terminate]  
/*  
 Author  : Brijesh Dixit  
 Update date : 09-Apr-2025  
 Description : Get Employment Contract Status for Each previous week terminated .................../Replicated from SA  
  Parameters : Exec [Usp_SA_Service_Employment_Status_Terminate]  
*/  
AS  
BEGIN  
 BEGIN TRY  
--  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  -- The # of rows affected ny the different commands  
  -- does not interest the application, so turn NOCOUNT ON  
  SET NOCOUNT ON  
  
 DECLARE @LastWeekMonday DATETIME=DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0))  
 DECLARE @LastWeekSunday DATETIME=DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0))  
   
 SELECT  ROW_NUMBER() OVER (  
   ORDER BY Ss.SelectionID ASC  
  ) AS 'Rownum'  
  ,StartDate=CONVERT(VARCHAR(15),E.EmploymentStartDate,101)  
  ,EndDate=CONVERT(VARCHAR(15),enddate.EmploymentExpectedEndDate,101)  
  ,ClientNameAndVMS=concat(nullif(CLI.ClientName,''),+ ' / ' + CCT.ClientContactName)  
  ,RM.RequirementID  
  ,RM.RequirementCode  
  ,JTM.JobTitleText AS JobTitle  
  --,LEFT(ISNULL(Rm.RequirementJobDescription,'--'), 150) + '...' AS JobDescription  
  ,LEFT(ISNULL(dbo.udf_StripHTML(Rm.RequirementJobDescription),'--'), 150) + '...' AS JobDescription  
  ,CM.CandidateID  
  ,CandidateName=ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),cm.Email)  
  ,CandidateEmail=CM.Email  
  ,CandidatePhone=STUFF((COALESCE(', ' + NULLIF(stuff(stuff(CM.Mobile, 4, 0, '-'), 8, 0, '-'), ''), '') +  
   COALESCE(' / ' + NULLIF(stuff(stuff(CM.Home, 4, 0, '-'), 8, 0, '-'), ''), '')), 1, 2, '')   
  ,EPSD.ProjectStatusComment  
  ,AccountManager=AM.DisplayUserName  
  ,TeamLead=TL.DisplayUserName  
 FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)  
  INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)  
   ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID  
  INNER JOIN MultipleSelection MS WITH(NOLOCK)   
   ON MS.MultipleSelectionID=oTxn.MultipleSelectionID  
    AND MS.ActionTaken=7  
  INNER JOIN Selection SS WITH(NOLOCK)  
   ON SS.SelectionID=MS.SelectionID  
  INNER JOIN CandidateMaster CM WITH(NOLOCK)  
   ON CM.CandidateID=SS.CandidateID  
  
  INNER JOIN RequirementMaster RM WITH(NOLOCK)  
   ON RM.RequirementID=SS.RequirementID  
  INNER JOIN JobTitleMaster JTM WITH(NOLOCK)  
   ON JTM.JobTitleID = RM.JobTitleID  
  INNER JOIN ClientMaster CLI WITH(NOLOCK)  
   ON CLI.ClientID=RM.ClientID  
  
  LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)  
   ON RVM.RequirementID=RM.RequirementID  
  LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)  
   ON CCT.ClientContactTxnID=RVM.ClientContactTxnID  
  LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)  
   ON RUT.RequirementID=RM.RequirementID  
  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)  
   ON AM.UserID=RUT.AccountManager  
  LEFT OUTER JOIN UserMaster TL WITH (NOLOCK)  
   ON TL.UserID=RUT.TeamLead  
  INNER JOIN Employment E WITH(NOLOCK)  
   ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID  
  INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)  
   ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID  
  LEFT OUTER JOIN (  
     SELECT EmploymentOATXNID,EmploymentExpectedEndDate,  
      RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
      FROM EmploymentEnd  
     ) enddate ON enddate.EmploymentOATXNID = eoTxn.EmploymentOATXNID AND destrank=1       
  WHERE EPSD.EmploymentProjectStatusMasterID=8 AND EOTXN.CompanyID = 14  
  AND E.ModifiedDate >=@LastWeekMonday  
  AND E.ModifiedDate<=@LastWeekSunday  
  
 SELECT LastWeekMonday =convert(varchar(15), @LastWeekMonday,101)  
   , LastWeekSunday =convert(varchar(15),@LastWeekSunday,101)  
     
     
      
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

