        
CREATE  PROCEDURE[dbo].[Usp_SC_JobSeeker_Login]        
-- =============================================            
-- Author:  Suchit Khunt            
-- Create date: 12-10-2022             
-- EXEC Usp_SC_JobSeeker_Login @UserEmail='aa' ,@CandidateID=null          
/*                    
Update History :-                    
----------------------------------------------------------------------------------------------------                    
SrNo.     UpdatedDate                    UpdatedBy                     Description                    
-----------------------------------------------------------------------------------------------------------                    
1.        24-SEPT 2025     Haresh Kyada        get candidate from candidateID if value is available                 
2.    14-OCT-2025  Haresh Kyada  give hired candidate priority to login on SA/SP and hired client ID  
3.    16-OCT-2025  Haresh Kyada  remove inner join with hired add left join                           
*/          
@UserEmail NVARCHAR(255) = ''    
,@CandidateID INT=0    
-- @Password  NVARCHAR(100) = ''            
AS            
BEGIN            
SET NOCOUNT ON;            
 BEGIN TRY            
            
 DECLARE @IsActive AS INT;            
            
  IF(@CandidateID=0 OR @CandidateID IS NULL)    
   BEGIN    
     SELECT TOP 1 @CandidateID=CM.CandidateID  
 FROM CandidateMaster CM  
  LEFT JOIN vw_SC_HiredCandidateList hired   
  ON hired.CandidateID = CM.CandidateID  
  where cm.Email= @UserEmail  
  ORDER BY hired.CandidateID DESC;  
   END    
  IF EXISTS (SELECT TOP 1 1 FROM  CandidateMaster CM WITH (NOLOCK) WHERE CM.CandidateID=@CandidateID) --AND CM.Password = @Password)            
   BEGIN               
    --This logic inherited from the SourceAbled            
    SET @IsActive = (CASE WHEN EXISTS ( SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = CF.CandidateID AND CF.FlagID IN(4,8) WHERE CM.CandidateID=@CandidateID)            
         THEN 0            
         ELSE 1            
         END);            
            
    SELECT TOP 1            
    CM.CandidateID              
    ,ISNULL(CM.FirstName,'') + ' ' + ISNULL(CM.LastName,'') AS DisplayUserName            
    ,CM.Email            
    ,CM.Mobile             
    ,hired.ClientID            
    ,CM.CompanyID            
    ,@IsActive AS IsActive               
    ,TalentChannelID = lnk.TalentChannelID         
    ,PasswordHashEncoded            
    ,Salt            
    ,IsHired = CASE            
                    WHEN Hired.CandidateID > 0            
      THEN             
       1            
      ELSE             
       0            
     END,            
    FinanceClientID = (CASE WHEN hired.ClientID > 0 THEN (SELECT Top 1 ISNULL(FinanceClientID,0) FROM FinanceSourceProsClientMapping ss WITH(NOLOCK) WHERE ss.ClientID =  hired.ClientID)            
        ELSE 0 END)            
    ,CM.CountryID         
 ,TW.IsActivate TFAutheticationIsActivate            
    FROM CandidateMaster CM WITH (NOLOCK)            
    LEFT JOIN vw_SC_HiredCandidateList hired WITH(NOLOCK) ON hired.CandidateID = CM.CandidateID          
 LEFT JOIN CandidateTwoFactorAuthentication TW WITH(NOLOCK) ON TW.CandidateID = CM.CandidateID       
 LEFT JOIN LinkedServerMaster lnk WITH(NOLOCK) ON lnk.CompanyID  = CM.CompanyID            
    WHERE CM.CandidateID=@CandidateID --AND CM.Password = @Password            
   END            
  ELSE IF  EXISTS (SELECT TOP 1 1 FROM  TalentArbor.dbo.CandidateMaster CM WITH (NOLOCK) WHERE CM.CandidateID=@CandidateID)--AND CM.Password = @Password)            
   BEGIN             
    --This logic inherited from the SourceAbled            
    SET @IsActive = (CASE WHEN EXISTS ( SELECT 1 FROM TalentArbor.dbo.CandidateFlag CF WITH (NOLOCK) LEFT JOIN TalentArbor.dbo.CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = CF.CandidateID AND CF.FlagID IN(4,11) WHERE CM.CandidateID=@CandidateID)   
  
         
         THEN 0            
         ELSE 1            
         END);            
            
    SELECT TOP 1            
    CM.CandidateID              
    ,ISNULL(CM.FirstName,'') + ' ' + ISNULL(CM.LastName,'') AS DisplayUserName            
    ,CM.Email            
    ,CM.Mobile             
    ,hired.ClientID            
    ,CM.CompanyID            
    ,@IsActive AS IsActive               
    ,3 as TalentChannelID            
    ,PasswordHashEncoded            
    ,Salt            
    ,IsHired = CASE                WHEN Hired.CandidateID > 0            
      THEN             
       1            
      ELSE             
       0            
     END,            
    FinanceClientID = (CASE WHEN hired.ClientID > 0 THEN (SELECT Top 1 ISNULL(FinanceClientID,0) FROM TalentArbor.dbo.FinanceSourceProsClientMapping ss WITH(NOLOCK) WHERE ss.ClientID = hired.ClientID)            
        ELSE 0 END)            
    ,CM.CountryID         
 ,TW.IsActivate TFAutheticationIsActivate          
    FROM TalentArbor.dbo.CandidateMaster CM WITH (NOLOCK)            
     LEFT JOIN TalentArbor.dbo.vw_SC_HiredCandidateList hired WITH(NOLOCK) ON hired.CandidateID = CM.CandidateID        
  LEFT JOIN TalentArbor.dbo.CandidateTwoFactorAuthentication TW  WITH(NOLOCK) ON TW.CandidateID = CM.CandidateID           
    WHERE CM.CandidateID=@CandidateID --AND CM.Password = @Password            
   END;             
 END TRY            
 BEGIN CATCH             
     EXEC uspErrorHandling;            
 END CATCH;            
SET NOCOUNT OFF;            
END

GO

