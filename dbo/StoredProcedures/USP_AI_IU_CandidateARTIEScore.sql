
CREATE PROCEDURE [USP_AI_IU_CandidateARTIEScore]
-- =============================================
-- Author		: Sunil Jadhav
-- Create date	: 01 March 2023
-- Description	: Insert or Update CandidateARTIEScore
-- =============================================
--DECLARE
 @CandidateID                             INT=0
,@RequirementID                           INT=0
,@CandidateScore                          INT=0
,@CandidateRangamScore                    INT=0
,@CandidateEducationScore	              INT=0
,@CandidateExperienceScore                INT=0
,@CandidateSematicScore	                  INT=0
,@CandidateSkillScore	                  INT=0
,@ResumeCreatedDate	                      DATETIME = NULL 
,@Distance                                Numeric (5,2) =0
,@Label                                   VARCHAR(250)  =NULL
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		
		IF(@CandidateID>0 AND @CandidateID IS NOT NULL )
			BEGIN
				IF  Exists (Select 1 from CandidateMaster With (NOLOCK) WHERE CandidateID=@CandidateID)
					BEGIN

						INSERT INTO CandidateARTIEScore (
						CandidateID   ,           
						RequirementID,            
						CandidateScore,	                 
						CandidateRangamScore  ,   
						CandidateEducationScore	, 
						CandidateExperienceScore ,
						CandidateSematicScore	, 
						CandidateSkillScore	  ,   
						ResumeCreatedDate	,     
						Distance,
						Label 
						)                
						VALUES 
						(
						 @CandidateID               
						,@RequirementID             
						,@CandidateScore                    
						,@CandidateRangamScore      
						,@CandidateEducationScore	
						,@CandidateExperienceScore  
						,@CandidateSematicScore	    
						,@CandidateSkillScore	    
						,@ResumeCreatedDate	        
						,@Distance
						,@Label                  
						)
						--SET  @CandidateEducationTxnID=IDENT_CURRENT('CandidateEducationtxn')
					END
				ELSE
				 IF  Exists (Select 1 from CandidateARTIEScore With (NOLOCK) WHERE CandidateID = @CandidateID AND RequirementID = @RequirementID  )
					BEGIN
						UPDATE CandidateARTIEScore
							SET CandidateID             =  @CandidateID  ,             
							   RequirementID            =  @RequirementID  ,           
							   CandidateScore           =  @CandidateScore	  ,                                 
							   CandidateRangamScore    	=  @CandidateRangamScore  ,    
							   CandidateEducationScore  =  @CandidateEducationScore	,
							   CandidateExperienceScore =  @CandidateExperienceScore , 
							   CandidateSematicScore	=  @CandidateSematicScore	,    
							   CandidateSkillScore	    =  @CandidateSkillScore	 ,   
							   ResumeCreatedDate	    =  @ResumeCreatedDate	,        
							   Distance 				=  @Distance ,
							   Label                    =  @Label
						WHERE  CandidateID=@CandidateID AND RequirementID = @RequirementID 
					END								
			END

			SELECT @CandidateID ,  @RequirementID 

    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

