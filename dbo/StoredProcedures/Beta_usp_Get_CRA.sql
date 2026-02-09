CREATE PROCEDURE [Beta_usp_Get_CRA]         
-- Author  : Haresh Kyada        
-- CreatedOn : 03/05/2019        
-- Description : Get Right To Represent Details From SelectionID...............            
-- Parameters : EXEC  [dbo].[Beta_usp_Get_CRA] 11443347        
-- SrNo Updated Date  Updated By      Desc         
-- 1    06 SEPT 2024  Srishti Gaur  CABID:10788 Added a CRA  for Travelers Client           
@SelectionID INT = 0        
AS        
BEGIN        
 BEGIN TRY        
  SET NOCOUNT ON        
          
  SELECT         
   ViewName=        
   CASE WHEN CLM.ClientID=236 THEN 'consent' --JNJ IRELAND        
   WHEN CLM.ClientID=115 THEN 'sanofi' --sanofi        
   WHEN CLM.ClientID=39 THEN 'jnj' --johnson and johnson        
   WHEN CLM.ClientID in(106,227) THEN --pfizer and pfizer rci          
    'pfizer'         
   WHEN CLM.ClientID in(29) THEN        
    'frontier'        
   WHEN CLM.ClientID in(234) THEN        
    'commonwealthpa'        
   WHEN CLM.ClientID in(270) THEN  -- Intel        
    'intel'        
                   
   WHEN CLM.ClientID in(255) THEN --255-live        
    'ProcterGamble'          
   WHEN CLM.ClientID in(345) THEN --345-live        
    'JohnDeere'         
   WHEN CLM.ClientID in(191) THEN --191-live        
    'Abbvie'       
   WHEN CLM.ClientID in(4475) THEN       
    'TravelersTeamProgram'       
   ELSE         
    'cra'         
   END           
   ,FromEmailID=FM.FromEmailID        
   ,StaffingEmail=fm.Email        
   ,ClientCompanyName=CAT.ClientAccountName        
   ,S.CompanyID        
   ,S.SelectionID        
   ,IsSignature=CASE WHEN CLM.ClientID IN(29,234,236,270,345,191) THEN 0 ELSE 1 END --JNJ IRELAND 29 -Frontier Communications,234 Commonwealth PA        
   ,CM.CandidateID        
   ,CandidateName=NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')         
   ,CandidateEmail=CM.Email        
   ,CM.Birthdate          
   ,RM.RequirementID        
   ,RM.ClientID        
   ,CLM.ClientAccountTypeID        
   ,RequirementCode=CASE WHEN CLM.ClientID in(106,227,4475) THEN --106,227 SET LIVE        
     CASE WHEN RM.ClientJobCode IS NOT NULL OR RM.ClientJobCode<>'' THEN         
      ''+ISNULL(RM.ClientJobCode,'')         
     ELSE        
      RM.RequirementCode         
     END        
    WHEN CLM.ClientID=39 THEN        
     ISNULL(RM.ClientJobCode,RM.RequirementCode)         
    ELSE         
     RM.RequirementCode        
    END        
   ,ClientJobCode=CASE WHEN CLM.ClientID in(106,227,4475) THEN  ''+ISNULL(RM.ClientJobCode,'') ELSE RM.ClientJobCode END        
   ,ClientName=CASE WHEN CLM.ClientID=227 THEN 'Pfizer' ELSE clm.ClientName END -- chnages 220 to 227        
   ,CRA.ClientCRAEmail        
   ,JobTitleText = CASE WHEN CLM.ClientID in (4475) THEN  ''+ISNULL(RM.ClientJobTitle,'') ELSE JTM.JobTitleText END           
        
   ,pTxn.ProspectiveID        
   ,PV.VendorID        
   ,Ms.UserID        
   ,SM.SubmissionID        
   ,SM.IsRTS        
   ,SubjectLine=CASE WHEN RM.ClientID IN(106,227) THEN  --106,227 SET LIVE        
     CASE WHEN CLM.ClientID=227 -- 227 SET LIVE        
      THEN 'Pfizer'         
     ELSE        
       clm.ClientName         
     END +' RTR-' +ISNULL(RM.ClientJobCode,'')+' '+NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')        
    WHEN RM.ClientID =39 THEN --johnson and johnson        
     ISNULL(rm.ClientJobCode,RM.RequirementCode) +' - '+NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')        
    ELSE         
     RM.RequirementCode +' - ' +NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')        
    END        
            
   ,CCRA.FileContent        
   ,IsAttachment=CASE WHEN CLM.ClientID IN(29,234,236,270,345,191,4475) THEN 1 ELSE 0 END -- 29 frontier and 234-Commonwealth PA        
   ,[Password]=CASE WHEN CLM.ClientID=29 THEN 'frontier' ELSE '' END            
   ,FORMAT(MS.ActionTakenDate , 'MM/dd/yyyy HH:mm:ss tt') as 'ActionTakenDate'         
   ,UM.DisplayUserName        
   FROM Selection S WITH(NOLOCK)        
   INNER JOIN CandidateMaster CM WITH(NOLOCK)         
    ON CM.CandidateID=S.CandidateID        
   INNER JOIN RequirementMaster RM WITH(NOLOCK)         
    ON RM.RequirementID=S.RequirementID        
   LEFT JOIN JobTitleMaster JTM WITH(NOLOCK)         
    ON JTM.JobTitleID=RM.JobTitleID        
   INNER JOIN ClientMaster CLM WITH(NOLOCK)         
    ON RM.ClientID=CLM.ClientID        
   INNER JOIN ClientAccountType CAT WITH(NOLOCK)         
    ON CAT.ClientAccountTypeID=CLM.ClientAccountTypeID        
   LEFT JOIN ClientCRA CRA WITH(NOLOCK)         
    ON CRA.ClientID=CLM.ClientID        
   --Prospective Details         
   LEFT JOIN (SELECT FEM.ClientAccountTypeID, FEM.FromEmailID,FEM.Email FROM FromEmailMaster FEM WITH(NOLOCK) WHERE FromEmailID IN(1,17,339)        
   ) FM on FM.ClientAccountTypeID=CLM.ClientAccountTypeID        
        
   INNER JOIN MultipleSelection MS WITH(NOLOCK)         
    ON MS.SelectionID=S.SelectionID AND Ms.ActionTaken=2 --pending for action        
   INNER JOIN ProspectiveTXN pTxn WITH(NOLOCK)         
    ON pTxn.MultipleSelectionID=MS.MultipleSelectionID        
   LEFT JOIN ProspectiveVendor PV WITH(NOLOCK)        
    ON PV.ProspectiveID=pTxn.ProspectiveID        
   --submission Details        
   LEFT JOIN MultipleSelection MSsub WITH(NOLOCK)        
    ON MSsub.SelectionID=S.SelectionID AND MSsub.ActionTaken=3 -- check ISRTS Done        
   LEFT JOIN SubmissionTXN sTxn WITH(NOLOCK)        
    ON sTxn.MultipleSelectionID=MSsub.MultipleSelectionID        
   LEFT JOIN SubmissionMaster SM WITH(NOLOCK)        
    ON SM.SubmissionID=stxn.SubmissionID        
   LEFT JOIN CandidateCRA CCRA WITH(NOLOCK)         
    ON CCRA.SelectionID=S.SelectionID        
   LEFT JOIN UserMaster UM WITH(NOLOCK)         
    ON UM.UserID=MS.UserID        
        
  WHERE s.SelectionID=@SelectionID        
           
  SET NOCOUNT OFF        
 END TRY        
        
 BEGIN CATCH        
  EXEC uspErrorHandling        
 END CATCH;        
END

GO

