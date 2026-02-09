



CREATE PROCEDURE [Usp_AI_IU_skillSource]
-- ==================================================================================
-- Author       : Sunil jadhav
-- Create date	: 20-Sep-2022
-- Description	: UPDATE skillSource table for API 
-- Parameters	: Exec [Usp_AI_IU_skillSourceAPI] 'value'
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- ==================================================================================
--DECLARE 
@Skills varchar (MAX)=NULL, 
@Source varchar (25) =NULL


AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON; 
			 DECLARE @USERID int = 0,
			         @ID INT =0 

			 Select @USERID = Userid from UserMaster WITH(NOLOCK) WHERE DisplayUserName like '%artie%'	and UserEmail = 'ARTIE@rangam.com'


  IF (@Skills  IS NOT NULL or @Skills <>'' AND @Source IS NULL OR @Source ='') 
     BEGIN
            IF NOT EXISTS (SELECT top 1 SkillSourceID from [SkillSource] WITH (NOLOCK) WHERE Skills =@Skills AND(ISDeleted=1 OR ISDeleted=NULL) ORDER BY SkillSourceID ASC )
               BEGIN
                     INSERT INTO [SkillSource](
                                             Skills,
                                             [Source],
                                             ProcessedSkill,
                                             [Count],
											 CreatedBy,
                                             CreatedDate,
											 ISDeleted
                                             )
           	        			        VALUES (
           	        		                 @Skills,
           	        			        	 @Source,
           	        			        	 @Skills,
           	        			        	 1,
								        	 @USERID,
           	        			        	 Getdate (),
											 0
           	        		   	             )
                           		        							
						   SET @ID =  SCOPE_IDENTITY();
						  
              END 
     ELSE
	  BEGIN 
	  IF EXISTS (SELECT top 1 SkillSourceID 
	                FROM [SkillSource] WITH (NOLOCK) 
	                WHERE Skills =@Skills AND ISDeleted=1 
					AND ([Source] <>'SkillMaster' or [Source] <>'RequirementSkill')
					ORDER BY SkillSourceID ASC )
           BEGIN
		   UPDATE [SkillSource]
		         SET ISDeleted=0
				 WHERE Skills =@Skills AND ISDeleted=1 
				 AND SkillSourceID =(SELECT top 1 SkillSourceID from [SkillSource] WITH (NOLOCK) WHERE Skills =@Skills AND ISDeleted=1 ORDER BY SkillSourceID ASC)

				 SET @ID= (SELECT SkillSourceID from [SkillSource] WITH (NOLOCK) WHERE Skills =@Skills AND ISDeleted=0 )
		   END
	ELSE 		    
	  IF EXISTS (SELECT top 1 SkillSourceID 
	                FROM [SkillSource] WITH (NOLOCK) 
	                WHERE Skills =@Skills AND ISDeleted=1 
					AND ([Source] ='SkillMaster' or [Source] ='RequirementSkill')
					ORDER BY SkillSourceID ASC )
	       BEGIN
		   		UPDATE [SkillSource]
		         SET ISDeleted=0,
				     [Source]=@Source
				 WHERE Skills =@Skills AND ISDeleted=1 
				 AND SkillSourceID =(SELECT top 1 SkillSourceID from [SkillSource] WITH (NOLOCK) WHERE Skills =@Skills AND ISDeleted=1 ORDER BY SkillSourceID ASC)

				 SET @ID= (SELECT SkillSourceID from [SkillSource] WITH (NOLOCK) WHERE Skills =@Skills AND ISDeleted=0 )

	       END
		  
END
END


		   SELECT @ID SkillSourceID  
           


             SET NOCOUNT OFF;

          END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

