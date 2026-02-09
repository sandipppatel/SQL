

CREATE PROCEDURE [USP_AI_IU_CandidateSkillsMaster] 
--======================================================
-- Author		: Sunil Jadhav
-- Create date	: 02 May 2022
-- Description	: Insert Into CandidateSkillsMaster 
-- Parameters	: Exec [USP_AI_IU_CandidateSkillsMaster] 
--======================================================
/*

---- Update History
Sr.		  UpdatedOn		        UpdatedBy		                       Desc
1		10/August/2023		Anugrah Shrivastava	          Added Update Condition
*/
@CandidateID INT              =0,    
@Skills      VARCHAR (MAX)    =NULL ,    
@SkillsID    VARCHAR (MAX)    =NULL
 AS
     BEGIN
         BEGIN TRY
		          SET NOCOUNT ON
		IF NOT EXISTS (SELECT TOP 1 * from CandidateSkillsMaster WITH (NOLOCK) WHERE CandidateID=@CandidateID)
			 BEGIN
				  INSERT INTO CandidateSkillsMaster(
				                                    CandidateID ,
													Skills ,     
													SkillsID 
													) 
											VALUES(
											       @CandidateID,
												   @Skills,     
												   @SkillsID   
											      )	
			END
		ELSE
		BEGIN
			UPDATE CandidateSkillsMaster SET 
			Skills = @Skills, 
			SkillsID = @SkillsID 
			WHERE CandidateID = @CandidateID
		END									    
         END TRY
        BEGIN CATCH
	      EXEC dbo.uspErrorHandling;
        END CATCH;
     END;

GO

