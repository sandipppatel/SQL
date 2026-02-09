CREATE PROCEDURE [dbo].[Beta_usp_Smart_RequirementAssign]   
/*  
Author: Haresh Kyada  
Created date: 15th DEC 2019  
---------------------------------------------
UpdatedDate		UpdatedBy		Description
21/July/2025	Vaibhavi Raval	To display only open / pipeline / reopened jobs
29/Sep/2025     Sandip Patel    Comment the Code Line no 54, this code is that Those candidate is not return if existed in selection table.
                                Commented because candidate should be displayed in under requirement, even he in selection table.
*/  
@ClientID INT = 0,  
@CandidateID INT = 0 ,  
@ClientAccountTypeID INT = 1,  
@CompanyID TINYINT=0  
AS  
BEGIN  
  BEGIN TRY  
  SET NOCOUNT ON  
  SELECT RM.RequirementID  
     ,RM.RequirementCode  
     ,AD.CityName  
     ,AD.StateName  
     ,AD.ZIPCode  
     ,BaseAddress=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSe AD.BaseAddress END  
     ,jt.JobTitleText  
     ,Score  
     ,RT.PayRateToCandidate  
     ,ptm.PayRateTypeText  
     ,userAM.DisplayUserName as AccountManagerName  
     ,SRM.CandidateID  
    FROM    
     REQUIREMENTMASTER RM WITH (NOLOCK)  
     LEFT OUTER JOIN RequirementUserTxn rul WITH (NOLOCK) ON  rul.RequirementID = rm.RequirementID  
     LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON  rm.RequirementID = rl.RequirementID  
     left join Beta_vw_AddressDetail AD WITH(NOLOCK)ON AD.AddressID=RL.AddressID  
     LEFT OUTER JOIN JobTitleMASter jt WITH (NOLOCK) ON rm.JobTitleID = jt.JobTitleID   
     Left OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID  
     INNER JOIN ResumeMatch SRM WITH (NOLOCK) ON SRM.RequirementID=RM.RequirementID  
     left join RequirementRate RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID  
     left join PayRateTypeMaster PTM WITH(NOLOCK) ON PTM.PayRateTypeID=RT.PayRateTypeID  
     left join RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID  
     left join UserMaster userAM WITH(NOLOCK) ON userAM.UserID=RUT.AccountManager  
	 INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
    WHERE SRM.CandidateID = @CandidateID -- and SRM.Source='C'  
	AND RST.StatusID IN (1, 10, 11) AND RM.CompanyID = 1
    ----AND NOT EXISTS (Select 1 from Selection S WITH(NOLOCK) Where S.RequirementID = RM.RequirementID and S.CandidateID =  @CandidateID)  
    And (   
      (  
       (@ClientID IS NOT NULL AND @ClientID <> '' and @ClientID > 0 )   
        AND   
       (RM.ClientID = @ClientID)   
      )  
       OR  
      (  
       (@ClientID IS NULL OR @ClientID = '' OR @ClientID = 0 )   
        and 1 = 1   
      )  
     )  
    AND (  
      (  
       (@ClientAccountTypeID is not null AND @ClientAccountTypeID > 0)  
        AND   
        CLM.ClientAccountTypeID =  @ClientAccountTypeID  
      )    
       OR  
      (  
       (@ClientAccountTypeID IS NULL OR @ClientAccountTypeID = 0 )   
        and 1 = 1   
      )  
     )  
    
     Order by Score desc   
 SET NOCOUNT OFF  
  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

