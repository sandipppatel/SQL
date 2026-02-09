CREATE PROCEDURE [Beta_usp_Get_KeySkillViewLog]  
-- =============================================  
 -- Author  : Kruti Tur  
 -- Create date : 06-02-2019  
 -- Description : Get KeySkills ViewLog  
 -- Parameters : Exec [Beta_usp_Get_KeySkillViewLog] 1,1253425  
-- =============================================  
------------------------------------------------------------------------------------------------------  
--SrNo. UpdatedDate     UpdatedBy       Description  
--1     31-Aug-2023     Kruti tur       Added condition : ORDER BY KeySkillDate,ViewLogId DESC  
--2     28-Feb-2024     Kruti tur       Added ClientHiringManagerMaster,ClientContactTxn joins to bring HM, VM manager role logs  
--2		12 NOV 2024		Haresh Kyada	replace date format mm-dd-yyyy to MM/dd/yyyy standard in Sourcepros           
------------------------------------------------------------------------------------------------------  
  
 @CompanyID tinyint=1  
,@CandidateId int =0   
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
  
    SELECT   
        [ViewLogId]  
     ,ckv.[CandidateId]  
     ,FORMAT(KeySkillDate, 'MM/dd/yyyy') as KeySkillDate  
     ,[SubmittedTo]  
     ,FORMAT(KeySkillPushDate, 'MM/dd/yyyy') as KeySkillPushDate  
     ,[InternalExternal]  
     ,ckv.[ClientId]  
	 ,FORMAT(ckv.[CreatedDate], 'MM/dd/yyyy') AS CreatedDate
     ,ckv.[CreatedBy]  
     ,um.DisplayUserName as UserName  
    -- , umsto.DisplayUserName as SubmittedToName  
    ,CASE WHEN InternalExternal  = 'External' THEN   
    IsNULL(chmm.ClientHiringManagerName,cct.ClientContactName)   
    ELSE umsto.DisplayUserName END AS SubmittedToName  
     ,cm.ClientName as ClientName  
     ,CONCAT(cdm.FirstName, ' ', cdm.LastName) AS CandidateName  
    FROM [dbo].[CandidateKeySkillViewLog] ckv  
    INNER JOIN ClientMaster cm ON cm.ClientID = ckv.ClientId  
    INNER JOIN UserMaster um ON um.UserID = ckv.CreatedBy   
    INNER JOIN CandidateMaster cdm ON cdm.CandidateID = ckv.CandidateId  
    LEFT OUTER JOIN UserMaster umsto ON umsto.UserID = ckv.SubmittedTo  
    LEFT OUTER JOIN ClientHiringManagerMaster chmm ON chmm.ClientID = ckv.ClientId and SubmittedTo = chmm.ClientHiringManagerID  
    LEFT OUTER JOIN ClientContactTxn cct ON cct.ClientID = ckv.ClientId  and SubmittedTo = cct.ClientContactTxnID  
     WHERE ckv.CandidateId= @CandidateId  
     ORDER BY KeySkillDate DESC,ViewLogId DESC  
       
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO

