        
CREATE   PROCEDURE [dbo].[Usp_SC_JobSeeker_I_Register]                
-- =============================================                
-- Author  : Haresh Kyada                
-- Create date : 09 SEPT 2022                
-- Description : Register Job Seeker                
-- =============================================            
/*                  
Update History :-                  
----------------------------------------------------------------------------------------------------                  
SrNo.                        UpdatedDate                    UpdatedBy                     Description                  
-----------------------------------------------------------------------------------------------------------                    
1.        22-Apr-2025     Srishti Gaur    Added ProfileUpdatedon                 
2.    08-May-2025   Aravindhan   IsRar value is set according to CompanyID      
3.   23-Oct-2025 Ravisha  changed the position of CandidatePreferredCommunication  
-- =============================================                  
*/               
@FirstName VARCHAR(50)                
,@LastName VARCHAR(50)                
,@Email VARCHAR(255)                
,@Password NVARCHAR(200)                
,@CountryID INT                
,@CandidateSourceMasterID INT=12                
,@PasswordHashEncoded NVARCHAR(4000) = NULL                
,@Salt AS VARBINARY(32) = NULL                
,@CompanyID INT              
AS                
BEGIN                
 SET NOCOUNT ON;                    
    BEGIN TRY                  
  DECLARE @CandidateID INT=0                
  IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email)        
   BEGIN                
    INSERT INTO CandidateMaster              
 (              
  FirstName,              
  LastName,              
  Email,              
  Password,              
  CountryID,              
  CandidateSourceMasterID,              
  PasswordHashEncoded,              
  Salt,               
  CompanyID            
  ,ProfileUpdatedOn,            
  IsRar            
 )                
    VALUES              
 (              
  @FirstName,              
  @LastName,              
  @Email,              
  @Password,              
  @CountryID,              
  @CandidateSourceMasterID,              
  @PasswordHashEncoded,@Salt,               
  @CompanyID ,            
  GETDATE(),            
  CASE  WHEN @CompanyID =14 then 1 else 0 END            
 )                
    SET @CandidateID = IDENT_CURRENT('CandidateMaster')         
 IF(@CandidateID>0)      
  BEGIN      
   INSERT INTO CandidatePortal(PortalName,CandidateID      
   ,CreatedBy,CreatedDate,PortalNameID,CompanyID      
   )      
   select 'TalentArbor',@CandidateID,55,GETDATE(),19,@CompanyID      
  
     -- Insert or update CandidatePreferredCommunication    
 IF EXISTS (    
  SELECT 1 FROM CandidatePreferredCommunication WITH(NOLOCK)    
  WHERE CandidateID = @CandidateID    
 )    
 BEGIN    
  -- Update existing record to set SMS as preferred    
  UPDATE CandidatePreferredCommunication    
  SET     
   IsSMS = 1,    
   IsEmail = 0,    
   IsPhone = 0,    
   IsOther = 0    
  WHERE CandidateID = @CandidateID;    
 END    
 ELSE    
 BEGIN    
  -- Insert new record with SMS as preferred    
  INSERT INTO CandidatePreferredCommunication (    
   CandidateID,    
   IsEmail,    
   IsPhone,    
   IsOther,    
   IsSMS    
  )    
  VALUES (    
   @CandidateID,    
   0,  -- IsEmail    
   0,  -- IsPhone    
   0,  -- IsOther    
   1   -- IsSMS    
  );    
 END    
  END      
 END                
  SELECT @CandidateID AS CandidateID                
    END TRY                
    BEGIN CATCH                
        EXEC uspErrorHandling;                
    END CATCH;                
    SET NOCOUNT OFF;                
END;

GO

