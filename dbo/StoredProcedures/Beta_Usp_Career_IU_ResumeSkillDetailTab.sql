

CREATE PROCEDURE [Beta_Usp_Career_IU_ResumeSkillDetailTab]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 18-Aug-2023
-- Description	: Insert/update SkillDetail for individual Candidate
--Parameter	:	EXEC [Beta_Usp_Career_IU_ResumeSkillDetailTab] 1250876
-- =============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       23 oct 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 
-- 2)		  Kruti tur			 06 Dec 2023	Added SkillDetailWaySkillUsed to insert and update way skill used in skilldetail.
-- =============================================
	-- Add the parameters for the stored procedure here		
	     @CandidateID INT = 0	
		,@SkillDetailID INT=0
		,@SkillsID INT=0--for Resume skill
		,@SkillID INT=0--from skillmaster 
		,@SkillLevelID INT=0
		,@LastUsed INT=null
		,@YearsUsed NUMERIC(8,2)=null
		,@ResumeID INT=0
		,@WaySkillUsed varchar(255) = null
		,@CompanyID INT = 1
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	if(@LastUsed=0)
		begin
			set @LastUsed=null
		end


	IF (@CandidateID <> 0)
		BEGIN

		IF (@ResumeID = 0 or @ResumeID is null)

			BEGIN
				SELECT @ResumeID = ResumeID
				FROM CandidateResume  WITH(NOLOCK)
				WHERE CandidateID = @CandidateID
			END
		IF (@ResumeID = 0 or @ResumeID is null)
		BEGIN
			INSERT INTO [dbo].[CandidateResume]
           ([CreatedDate]
           ,[CandidateID]
           ,[CompanyID])
			 VALUES (GETDATE()
           ,@CandidateID
           ,1)

		   SET @ResumeID  = IDENT_CURRENT('CandidateResume');
		END



			IF (@ResumeID > 0)
				BEGIN
					--Skills
					SELECT @SkillsID=SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID
					IF(@SkillsID=0)
						BEGIN
							INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )  
								VALUES (@ResumeID,@CompanyID ) 
							SET  @SkillsID=IDENT_CURRENT('ResumeSkills')							
						END

	IF(@SkillDetailID=0)
			BEGIN
						INSERT INTO [dbo].[SkillDetail]
						   ([SkillID]
						   ,[SkillLevelID]
						   ,[LastUsed]
						   ,[YearsUsed]
						   ,[SkillsID]
						   ,[CompanyID])
						VALUES( @SkillID
							,@SkillLevelID
							,@LastUsed
							,@YearsUsed
							,@SkillsID
							,@CompanyID)
                	SET @ID=IDENT_CURRENT('SkillDetail')

	
	------------------------------------------- Added by Kruti -----------------------------------				
					
					INSERT INTO [dbo].[SkillDetailWaySkillUsed]
							   ([SkillDetailID]
							   ,[WaySkillUsed])
						 VALUES
							   (@ID
							   ,@WaySkillUsed)
						
------------------------------------------- Added End by Kruti -----------------------------------				
					DECLARE @PriorityLevel INT =0,
					        @UserID INT = 2600

				SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))
				IF(@ID <> 0)
				BEGIN
					EXEC USP_AI_IU_SkillDetailPriorityLevel @ID, @PriorityLevel, @UserID
					END
            END 
				ELSE
					BEGIN
						IF EXISTS (SELECT 1 FROM SkillDetail WITH(NOLOCK) WHERE SkillDetailID=@SkillDetailID) --Check PK	
						BEGIN
							UPDATE [dbo].SkillDetail
									SET	SkillsID=@SkillsID
										,SkillID=@SkillID
										,SkillLevelID=@SkillLevelID
										,LastUsed=@LastUsed
										,YearsUsed=@YearsUsed
									WHERE SkillDetailID=@SkillDetailID
							SET @ID = @SkillDetailID
------------------------------------------- Added End by Kruti -----------------------------------			

if  EXISTS (SELECT 1 FROM [SkillDetailWaySkillUsed] WITH(NOLOCK) WHERE SkillDetailID=@SkillDetailID)  
BEGIN 
UPDATE [dbo].[SkillDetailWaySkillUsed]
								   SET [WaySkillUsed] = @WaySkillUsed
								 WHERE [SkillDetailID] = @SkillDetailID
END 

ELSE 
BEGIN 
INSERT INTO [dbo].[SkillDetailWaySkillUsed]
							   ([SkillDetailID]
							   ,[WaySkillUsed])
						 VALUES
							   (@ID
							   ,@WaySkillUsed)
END 




							
------------------------------------------- Added End by Kruti -----------------------------------			
						SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
							WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))
						IF(@ID <> 0)
						BEGIN
							EXEC USP_AI_IU_SkillDetailPriorityLevel @ID, @PriorityLevel, @UserID
						END
						END
					END
				END
		END     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

