
  
  
  
CREATE PROCEDURE [dbo].[Usp_SA_Service_Employment_Contract_Status]  
/*  
 Author  : Brijesh Dixit  
 Update date : 09-Apr-2025  
 Description : Get Employment Contract Status for Each previous week .................../Replicated from SA  
  Parameters : Exec [Usp_SA_Service_Employment_Contract_Status]  
*/  
AS  
BEGIN  
 BEGIN TRY  
--  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  -- The # of rows affected ny the different commands  
  -- does not interest the application, so turn NOCOUNT ON  
  SET NOCOUNT ON  
  
 SELECT  ROW_NUMBER() OVER (  
   ORDER BY S.SelectionID ASC  
  ) AS 'Rownum'  
  ,isnull(CM.FirstName,'') + ' ' + isnull(CM.LastName,'') AS 'CandidateName'  
  ,RM.RequirementCode  
  ,CLM.ClientName  
  ,isnull(CCT.ClientContactName,'--') as VMSManager  
  ,isnull(ACname.DisplayUserName,'--') as AccountManagerName  
  ,isnull(TLname.DisplayUserName,'--') as TeamLead  
  ,EPSM.EmploymentProjectStatusText as 'Status'  
  ,EWCL.ProjectStatusComment  
  ,convert(varchar(10),Emp.EmploymentStartDate ,101)as StartDate  
  ,isnull(convert(varchar(10),a.EmploymentExpectedEndDate,101),'--') as EndDate  
  ,s.RequirementID  
  ,s.CandidateID  
  FROM Selection S WITH(NOLOCK)  
   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID  
   INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID  
   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID= S.RequirementID  
   INNER JOIN ClientMaster ClM WITH(NOLOCK) ON CLM.ClientID= RM.ClientID  
   LEFT OUTER JOIN RequirementVMSManager RVM  WITH(NOLOCK)  on RVM.RequirementID=RM.RequirementID  
   LEFT OUTER JOIN ClientContactTxn CCT  WITH(NOLOCK) on CCT.ClientContactTxnID=RVM.ClientContactTxnID  
   LEFT OUTER JOIN RequirementUserTxn RUT  WITH(NOLOCK)  on RUT.RequirementID=RM.RequirementID  
   LEFT OUTER JOIN UserMaster ACname  WITH(NOLOCK)  on ACname.UserID=RUT.AccountManager  
   LEFT OUTER JOIN UserMaster TLname  WITH(NOLOCK)  on TLname.UserID=RUT.TeamLead  
   INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID  
   INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID  
   INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID  
   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID  
   INNER JOIN EmploymentProjectStatusDetail  EWCL   
    WITH(NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID  
   INNER JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK) ON   
     EPSM.EmploymentProjectStatusMasterID=EWCL.EmploymentProjectStatusMasterID   
   LEFT OUTER JOIN (  
     SELECT EmploymentOATXNID,EmploymentExpectedEndDate,  
     RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank  
     FROM EmploymentEnd    
     ) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND destrank=1  
  WHERE S.COMPANYID=14 AND EWCL.EmploymentProjectStatusMasterID in(2,3)  
   AND EWCL.ProjectStatusDate>=DATEADD(wk,DATEDIFF(wk,7,GETDATE()),0)  
   and EWCL.ProjectStatusDate<=DATEADD(wk,DATEDIFF(wk,7,GETDATE()),6)  
     
      
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

