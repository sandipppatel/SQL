
CREATE PROCEDURE [dbo].[Usp_SA_Service_OnBoardingReminder]  
/*  
 Author  : Brijesh  
 Created date: 09-Apr-2025  
 Description : List of On Boarding Reminder ... /Replicated from Sourceabled  
  Parameters : Exec [Usp_SA_Service_OnBoardingReminder]  
*/  
AS  
BEGIN  
 BEGIN TRY  
  --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
  
  IF OBJECT_ID('tempdb..#tbl') IS NOT NULL  
  BEGIN  
   DROP TABLE #tbl  
  END  
  
   
  
   SELECT ROW_NUMBER() OVER (  
     ORDER BY S.SelectionID  
     ) AS RecordNo  
    ,CM.FirstName + ' ' + ISNULL(CM.LastName, '') AS 'CandidateName'  
    ,RM.RequirementCode  
    ,JTM.JobTitleText  
    ,CL.ClientName  
    ,OAM.OfferAcceptedStartDate  
    ,OAM.OfferAcceptedEndDate  
    ,isnull(AMuser.UserID, 0) AS AMuserID  
    ,CL.ClientAccountTypeID  
    ,OAM.Comment  
    ,s.CompanyID  
   INTO #tbl  
   FROM Selection S WITH(NOLOCK)  
   INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID  
   INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID  
   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID  
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
   LEFT OUTER JOIN RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID  
   LEFT OUTER JOIN UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager  
   INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID  
   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID  
   INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
   INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID  
   WHERE SS.ActionID = 7  
    AND MS.ActionTaken = 7  
    AND HSM.HiringStatusID = 1  
    AND S.CompanyID= 14  
    AND DATEADD(dd, 0, DATEDIFF(dd, 0, MS.ActionTakenDate)) = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
   
   
   SELECT *  
   FROM #tbl  
   WHERE AMuserID <> 0  
  
  
   IF OBJECT_ID('tempdb..#tblEmail') IS NOT NULL  
   BEGIN  
    DROP TABLE #tblEmail  
   END  
      
     
   SELECT DISTINCT AMuserID  
    ,ClientAccountTypeID  
    ,CompanyID  
   INTO #tblEmail  
   FROM #tbl  
   WHERE AMuserID <> 0  
  
  
  
   SELECT DISTINCT ut.*  
    ,(  
     SELECT FM.Email       
     FROM UserMaster UM WITH(NOLOCK)  
      inner join UserCompanyTxn UCT WITH(NOLOCK)  
       on uct.CompanyID=14 and um.UserID=UCT.UserID  
      inner join FromEmailMaster FM WITH(NOLOCK)  
       on fm.FromEmailID=uct.FromEmailID  
     WHERE UM.UserID = ut.AMuserID  
     ) AS AMEmail  
   FROM #tblEmail ut where CompanyID=14  
  
   DROP TABLE #tbl  
  
   DROP TABLE #tblEmail  
  --END  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

