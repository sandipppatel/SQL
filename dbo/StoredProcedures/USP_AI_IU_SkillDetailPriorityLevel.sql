---ADD before Update 
--CREATE NONCLUSTERED INDEX Ix_SkillDetailPriorityLevel_SkillDetailID
--ON SkillDetailPriorityLevel (SkillDetailID)

CREATE PROCEDURE [dbo].[USP_AI_IU_SkillDetailPriorityLevel]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 23-08-2023
-- Description : Insert/update SkillDetailPriorityLevel for AI team 
-- =============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                               Changes 
-- 1)       Sunil Jadhav        09 Nov 2023       Ai module Skill detail Prority level     Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 
-- 2        Sunil Jadhav         13 Nov 2023      Avoid FK Error                            Added a chcek before insert update 
-- 3        Sunil Jadhav         26 Nov 2023      Updated logic To tunne the performance           to avoid unnessesory reads in where condition
-- =============================================

--DECLARE
@SkillDetailID  INT    =0,
@PriorityLevel  INT    =1,
@UserID         INT    =0
AS
BEGIN
	BEGIN TRY
		
		SET NOCOUNT ON;

   If NOT Exists (Select * from Usermaster With (NOLOCK) WHERE UserID=@UserID)
       BEGIN
        SELECT @UserID=55
       END


  IF  Exists (SELECT 1 From SkillDetail WITH (NOLOCK) WHERE SkillDetailID= @SkillDetailID ) 	
	BEGIN
         IF NOT Exists (SELECT 1 From SkillDetailPriorityLevel WITH (NOLOCK) WHERE SkillDetailID=@SkillDetailID ) 	
            BEGIN	

            		INSERT INTO SkillDetailPriorityLevel
            		(SkillDetailID ,
            		 PriorityLevel, 
            		 CreatedDate  , 
            		 ModifiedDate  ,
            		 UserID        
            		 )
            		 VAlues 
            		 (@SkillDetailID,
            		 @PriorityLevel,
            		 GETDATE(),
            		 GETDATE(),
            		 @UserID
            		 )
                
            END
        ELSE 
            BEGIN 

                     UPDATE SkillDetailPriorityLevel
                     SET PriorityLevel = @PriorityLevel,
                         ModifiedDate  = GETDATE(),
                                UserID = @UserID
                     WHERE SkillDetailID=@SkillDetailID
            
            END 
  END          
		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

