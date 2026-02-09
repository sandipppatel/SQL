CREATE PROCEDURE [USP_AI_IU_SkillsAddedTxn] 
--==========================================================
-- Author		: Sunil Jadhav
-- Create date	: 06 Nov 2022
-- Description	: Insert Into SkillsAddedTxn 
-- Parameters	: Exec [USP_AI_IU_SkillsAddedTxn] 4580,'12,34,12,341,34,1235,2421,343'
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- =============================================
--DECLARE
 @RequirementID  INT            = 0,---51398,---101418,
 @SkillsAddedID  VARCHAR(MAX)   = NULL, --- '186859,187520,187974,188245,189333', ---'189473,188518,187996,187651,187431,186936,180854,180417,180197,180133,179967,179964,178239,178070,177872,134446,130698,32505,26365,22016,20162,14067,9702,6620',
 @RequirementSkillsID	INT     = NULL,
 @UserId				INT		= 0 
AS
     BEGIN
         BEGIN TRY
		          SET NOCOUNT ON
				     

			 If NOT EXISTS (Select 1 from dbo.SkillAddedTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID  )
				  BEGIN
				  
					 
                           INSERT INTO dbo.SkillAddedTxn
                                  (                           
                                  RequirementID,                 
                                  SkillSourceID,
								  CreatedDate,
								  [NumberOfUpdates],
								  RequirementSkillsID,
								  UserID
		  	                	)
                           Select @RequirementID,
							        data, 
									GETDATE()
									,1
									,@RequirementSkillsID
									,@UserId 
									from DBO.split(@SkillsAddedID,',') 
						 

		      END 
        ELSE If EXISTS (Select 1 from dbo.SkillAddedTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID  )
				  BEGIN
				  
				 

                           INSERT INTO dbo.SkillAddedTxn
                                  (                           
                                  RequirementID,                 
                                  SkillSourceID,
								  CreatedDate,
								  [NumberOfUpdates],
								  RequirementSkillsID,
								  UserId
		  	                	)
							Select @RequirementID,
							        data, 
									GETDATE()
									, (select max(NumberOfUpdates)+1 from SkillAddedTxn where RequirementID=@RequirementID  )
									,@RequirementSkillsID
									,@UserId
									from DBO.split(@SkillsAddedID,',') 

												    
		      END 



         END TRY
        BEGIN CATCH
	   EXEC dbo.uspErrorHandling;
  END CATCH;
 END;

GO

