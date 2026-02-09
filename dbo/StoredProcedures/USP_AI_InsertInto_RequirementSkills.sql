CREATE PROCEDURE [USP_AI_InsertInto_RequirementSkills]     
--==========================================================    
-- Author  : Sunil Jadhav    
-- Create date : 02 May 2022    
-- Description : Insert RequiremnetSkills     
-- Parameters : Exec [USP_AI_InsertInto_RequirementSkills] 4580,'12,34,12,341,34,1235,2421,343','34,2421, 343',12    
--==========================================================    
--Change History     
--SR.No       Changed By         Date              Reason                           Changes     
-- 1)         Sunil Jadhav      26 May 2022        AI team requirement              Return RequirementSkillsID    
-- 2)    Sandip Patel     21 Sep 2022     Commented the UserID condition.    
-- 3)         Sunil jadhav      06 Nov 2022        calling 2 SP's                    Updates in RequirementSkills module     
-- 4)         Sunil jadhav      18 Sep 2023        AI Team Request                   Added Priority & Count Update 
-- 5)         Sunil Jadhav      12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database    
--==========================================================    
--DECLARE    
 @RequirementID  INT            = 0,    
 @SkillParsedID  VARCHAR(MAX)   = NULL,--'189267,177812,5230',    
 @SkillsAddedID  VARCHAR(MAX)   = NULL,    
 @UserID         INT            = 55,    
 @FlagID   INT            = 0    
    
 AS    
     BEGIN    
         BEGIN TRY    
         SET NOCOUNT ON    
      DECLARE @RequirementSkillsID int  = 0    
      SET @SkillsAddedID = REPLACE(REPLACE(REPLACE(@SkillsAddedID,'[',''),']',''), ' ', '')
      If NOT EXISTS (Select 1 from dbo.RequirementSkills WITH(NOLOCK) WHERE RequirementID=@RequirementID  )    
      BEGIN    
          
                           INSERT INTO dbo.RequirementSkills    
                                (                               
                                  RequirementID,                     
                                  SkillParsedID,    
                                  SkillsAddedID,    
								  UserID,    
								  FlagID,    
								  CreatedDate,    
								  ModifiedBy,    
								  ModifiedDate,    
								  ISActive    
								)    
							    VALUES    
                                (     
                                  @RequirementID,                     
								  REPLACE (REPLACE(@SkillParsedID,'[',''),']',''),    
                                  @SkillsAddedID,    
								  @UserID,    
								  @FlagID,    
								  GETDATE(),    
								  NULL,    
								  NULL,   
								  1    
								 )    
         SET @RequirementSkillsID = IDENT_CURRENT('RequirementSkills');     
           
       Exec [USP_AI_IU_SkillParsedTxn] @RequirementID,@SkillParsedID, @RequirementSkillsID    
    
          UPDATE [SkillSource]  
        SET [Count]= [Count]+1    
        WHERE SkillSourceID IN (SELECT DATA FROM DBO.split(@SkillParsedID,','))    
        Option (Maxrecursion 0 );  
        END     
    
   ELSE     
   BEGIN    
    If EXISTS (Select 1 from dbo.RequirementSkills WITH(NOLOCK) WHERE RequirementID=@RequirementID)    
      BEGIN    
      SELECT @RequirementSkillsID = RequirementSkillsID FROM  dbo.RequirementSkills WITH(NOLOCK) WHERE RequirementID =@RequirementID      
    
     DECLARE  @OPSkills  int   =NULL, @SPcnt  int  = 0    
    
       Select @SPcnt = Count(data) from dbo.Split(@SkillParsedID, ',')  Option (Maxrecursion 0 );  
       select @OPSkills = Count(1) from dbo.SkillParsedTxn SP WITH(NOLOCK)     
        where RequirementID = @RequirementID and IsActive = 1    
     
      If (@SPcnt <> @OPSkills)    
        BEGIN    
        
         Update dbo.RequirementSkills    
         set SkillParsedID=REPLACE (REPLACE(@SkillParsedID,'[',''),']',''),    
        FlagID=1,    
        ModifiedBy=@UserID,     
        ModifiedDate = GETDATE(),     
        ISActive = 1    
         where RequirementID=@RequirementID      
        end    
           
       Exec [USP_AI_IU_SkillParsedTxn] @RequirementID,@SkillParsedID, @RequirementSkillsID    
    
    
         UPDATE [SkillSource]  
          SET [Count]= [Count]+1    
       WHERE SkillSourceID IN (SELECT DATA FROM DBO.split(@SkillParsedID,','))  Option (Maxrecursion 0 );  
            
     END    
       END    
    
    
    SELECT @RequirementSkillsID as RequirementSkillsID     
        
     --DROP TABLE #PSkills1               
     --DROP TABLE #PSkills2               
        END TRY    
        BEGIN CATCH    
			EXEC dbo.uspErrorHandling; 
			SELECT 0 as RequirementSkillsID     
		END CATCH;    
 END;

GO

