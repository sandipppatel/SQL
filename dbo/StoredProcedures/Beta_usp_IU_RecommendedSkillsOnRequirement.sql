CREATE PROCEDURE [Beta_usp_IU_RecommendedSkillsOnRequirement]  
 -- =============================================  
 -- Author: Kruti Tur  
 -- Create date : 07/18/2022  
 -- Description :Store Skills into the SkillSource table, when recommendation skill doesn't exist in out database.  
 -- Parameters : Exec [Beta_usp_IU_RecommendedSkillsOnRequirement] @SkillName = 'html',@Source = 'Recommendation'  
--==============================================  
--Change History  
--Sr,No         Name               Date              CAB ID/Reason                       Changes   
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database   
-- =============================================  
 @SkillName varchar(255)=null,  
 @Source varchar(255)='Recommendation'  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @SkillID int=0;  
  SET @SkillID=(Select top 1 SkillSourceID from [SkillSource] WITH(NOLOCK) WHERE ProcessedSkill=@SkillName);  
    
  IF @SkillID > 0   
	BEGIN  
		select @SkillID as SkillID;  
	END;  
  ELSE      
	BEGIN  
	   /* Source Set as 'Recommendation' for recommended skills, SkillAlias,SkillCategory, NULL, createdate not required. as per Discussion with Jeevanshu 22 July 2022  
	   */  	 
     INSERT INTO [SkillSource]  
      (Skills,Source,Count, CreatedDate)  
     VALUES  
        (@SkillName,@Source,1, getdate())  
        SELECT SCOPE_IDENTITY() as SkillID;  
         END  
  SET NOCOUNT OFF;  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

