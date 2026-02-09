CREATE PROCEDURE [USP_AI_IU_SkillParsedTxn]   
--==========================================================  
-- Author  : Sunil Jadhav  
-- Create date : 06 Nov 2022  
-- Description : Insert Into SkillsAddedTxn   
-- Parameters : Exec [USP_AI_IU_SkillParsedTxn] 4580,'12,34,12,341,34,1235,2421,343'  
--==========================================================  
--Change History   
--SR.No       Changed By         Date                Reason                           Changes   
-- 1)         Sunil jadhav      18 Sep 2023         AI Team Request                Added Priority & Count Update   
-- 2)         Sunil Jadhav      12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- ============================================= 
--DECLARE  
 @RequirementID  INT            = 0,  
 @SkillsAddedID  VARCHAR(MAX)   =NULL, ---'189473,188518,187996,187651,187431,186936,180854,180417,180197,180133,179967,179964,178239,178070,177872,134446,130698,32505,26365,22016,20162,14067,9702,6620',  
 @RequirementSkillsID  INT      = 0   
  
  AS  
     BEGIN  
         BEGIN TRY  
            SET NOCOUNT ON  
  
    DECLARE @data Table (SkillSourceID INT , ID INT Identity (1,1) )  
		 INSERT INTO @data   
		 SELECT DATA FROM DBO.split(@SkillsAddedID,',') Option (Maxrecursion 0 );  
		 SELECT * from @Data  
  
    If NOT EXISTS (Select 1 from dbo.SkillParsedTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID  )  
      BEGIN  
        
                           INSERT INTO dbo.SkillParsedTxn  
                                  (                             
								   RequirementID,                   
								   SkillSourceID,  
								   CreatedDate,  
								   [NumberOfUpdates],  
								   RequirementSkillsID,  
								   IsActive,  
								   Priority  
									)  
									SELECT   
									  @RequirementID,  
									  SkillSourceID  ,  
									  GETDATE()  
									  ,1  
									  ,@RequirementSkillsID  
									  ,1  
									  ,ID  
									FROM @data  
        END   
        ELSE  
    If EXISTS (Select 1 from dbo.SkillParsedTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID  )  
      BEGIN  
     
     DECLARE @NumberOfUpdates int  = 0   
  
     SET @NumberOfUpdates = (select max(NumberOfUpdates)+1 from SkillParsedTxn where RequirementID=@RequirementID  )  
  
     --------Select SP.SkillSourceID, X.Data   
     Update dbo.SkillParsedTxn  
       SET IsActive = 0  
     from dbo.SkillParsedTxn SP WITH(NOLOCK)   
       LEFT JOIN  (SELECT DATA FROM DBO.split(@SkillsAddedID,','))  x on x.DATA = SP.SkillSourceID   
       WHERE RequirementID=@RequirementID and x.DATA is NOT null    
			Option (Maxrecursion 0 );  
  
                           INSERT INTO dbo.SkillParsedTxn  
                                  (                             
           RequirementID,                   
           SkillSourceID,  
           CreatedDate,  
           [NumberOfUpdates],  
           RequirementSkillsID,  
           IsActive,  
           Priority  
                       )  
  
    
  
       Select @RequirementID, X.SkillSourceID ,GETDATE(),@NumberOfUpdates,   
           @RequirementSkillsID, 1,  
           ID  
        from @data x  
         --LEFT JOIN dbo.SkillParsedTxn SP WITH(NOLOCK) on  --RequirementID=@RequirementID   
         -- x.SkillSourceID = SP.SkillSourceID   
        --WHERE  SP.SkillSourceID is null   
  
        END   
  
  
  
         END TRY  
        BEGIN CATCH  
    EXEC dbo.uspErrorHandling;  
  END CATCH;  
 END;

GO

