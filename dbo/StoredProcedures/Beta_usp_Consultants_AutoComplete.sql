
CREATE PROCEDURE [dbo].[Beta_usp_Consultants_AutoComplete]  
--=================================================================  
-- Author  : Haresh Kyada  
-- Created date: 02/13/2019  
-- Description : Get Candidate And Requirement For AutoComplete ...  
-- Parameters : Exec [Beta_usp_Consultants_AutoComplete] 'donna',1,0 
-- =============================================  
-- Change History   
-- No  Date				Author		Desc  
-- 1   23 Apr 2025		Ravisha		comment ClientAccountTypeID based condition
--=================================================================  
 @SearchTxt VARCHAR(200) = NULL  
,@AccountType INT = 0  
,@IsRequirement BIT=0 -- default Candiadte  
,@CompanyID TINYINT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF OBJECT_ID('tempdb..#Temp_Employees') IS NOT NULL  
   BEGIN  
    DROP TABLE #Temp_Employees  
   END  
  
  SELECT CM.CandidateID  
   ,RM.RequirementID  
   ,ISNULL(CM.FirstName,'') +' '+ ISNULL(CM.LastName,'') AS CandidateName   
   ,FirstName=ISNULL(CM.FirstName,'')   
   ,LastName=ISNULL(CM.LastName,'')   
   ,cm.Mobile  
   ,cm.Home  
   ,cm.Work  
   ,RM.RequirementCode  
  INTO #Temp_Employees  
  FROM Selection S WITH (NOLOCK)  
  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID  
  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID  
  INNER JOIN ClientMaster clm WITH(NOLOCK) on rm.ClientID=clm.ClientID  
  WHERE S.CompanyID=@CompanyID  
   AND SS.ActionID = 7  
   AND clm.ClientID <> 110  
   AND MS.ActionTaken = 7 AND OAM.HiringStatusID=2  
   AND EOTxn.EmploymentOATXNID IS NOT NULL  
   --AND ((@AccountType<>0 and clm.ClientAccountTypeID=@AccountType)  
   --   OR  
   --   (@AccountType=0 and 1=1))  
  
  CREATE NONCLUSTERED INDEX ix_SelectionId ON #Temp_Employees(CandidateID)   
  INCLUDE( RequirementID)  
    
  
  IF(@IsRequirement=0)  
   BEGIN  
    WITH CTE  
    AS  
    (  
     SELECT ROW_NUMBER() OVER(PARTITION BY TE.CandidateID ORDER BY TE.CandidateID ) RN,  
      TE.CandidateID,TE.CandidateName  
      ,TE.RequirementID,TE.RequirementCode   
     FROM #Temp_Employees TE  
      --WHERE TE.CandidateName LIKE '%' + @SearchTxt + '%'   
      WHERE TE.CandidateName LIKE '%' + @SearchTxt + '%'    
       OR TE.Mobile  like @SearchTxt + '%'    
       OR TE.Home  like @SearchTxt + '%'    
       OR TE.Work like @SearchTxt + '%'    
    )  
    SELECT CandidateID,CandidateName  
      ,RequirementID,RequirementCode  FROM CTE  WHERE RN=1      
   END  
  ELSe  
   BEGIN  
    WITH CTE  
    AS  
    (  
     SELECT ROW_NUMBER() OVER(PARTITION BY TE.RequirementID ORDER BY TE.RequirementID ) RN,  
      TE.CandidateID,TE.CandidateName  
      ,TE.RequirementID,TE.RequirementCode   
     FROM #Temp_Employees TE  
      WHERE TE.RequirementCode LIKE '%' + @SearchTxt + '%'   
    )  
    SELECT CandidateID,CandidateName  
      ,RequirementID,RequirementCode  FROM CTE  WHERE RN=1      
   END  
  
    
  
  DROP TABLE #Temp_Employees    
  
  
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

