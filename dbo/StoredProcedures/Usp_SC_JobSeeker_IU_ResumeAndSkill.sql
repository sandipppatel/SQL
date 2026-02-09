


CREATE PROCEDURE [Usp_SC_JobSeeker_IU_ResumeAndSkill]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: Insert or Update job seeker resume and skill
-- =============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       05 oct 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 
-- =============================================
@CandidateID INT=0
,@TotalYears DECIMAL(9,2)=0
,@ResumeSummary VARCHAR(MAX)=NULL
,@ExecutiveSummary VARCHAR(MAX)=NULL
,@CompanyID INT=1
,@SkillTxn TT_SC_CandidateSkillsType READONLY


AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0,@ResumeID INT=0,@ExperiencesID INT=0,@SkillsID INT=0
		
		

	IF(@CandidateID>0)
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM CandidateProfessionalSummaryDetails WITH(NOLOCK) WHERE CandidateID=@CandidateID)
					BEGIN
						INSERT INTO CandidateProfessionalSummaryDetails(ResumeSummary,ExecutiveSummary,ManagementSummary,CandidateID,UserID,CreatedOrModifiedDate,CompanyID)
						VALUES(@ResumeSummary,@ExecutiveSummary,NULL,@CandidateID,NULL,GETDATE(),@CompanyID)
					END
				ELSe
					BEGIN
						UPDATE CandidateProfessionalSummaryDetails
							SET ResumeSummary=@ResumeSummary
							,ExecutiveSummary=@ExecutiveSummary
						WHERE CandidateID=@CandidateID 
					END 

				
				SELECT @ResumeID=ResumeID FROM CandidateResume WITH(NOLOCK) WHERE CandidateID=@CandidateID
				IF (@ResumeID=0)
					BEGIN
						INSERT INTO CandidateResume(CandidateID,CompanyID)
						VALUES(@CandidateID,@CompanyID)
						SET  @ResumeID=IDENT_CURRENT('CandidateResume')
					END
				
				IF(@ResumeID>0)
					BEGIN
						--Experience
						SELECT @ExperiencesID=ExperiencesID FROM ResumeExperiences WITH(NOLOCK) WHERE ResumeID=@ResumeID
						IF @ExperiencesID=0
							BEGIN
								INSERT INTO ResumeExperiences(ResumeID,CompanyID)
								VALUES(@ResumeID,@CompanyID)
								SET  @ExperiencesID=IDENT_CURRENT('ResumeExperiences')
							END
						
						IF(@ExperiencesID>0 AND NOT EXISTS(SELECT 1 FROM ExperienceDetail WITH(NOLOCK) WHERE ExperiencesID=@ExperiencesID))
							BEGIN
								INSERT INTO [dbo].[ExperienceDetail]
									(TotalYears
									,USExperience
									,Notes
									,ExperiencesID
									,CompanyID
									)  
								VALUES 
									(@TotalYears
									,NULL
									,NULL
									,@ExperiencesID
									,@CompanyID
									) 
								SET  @ID=IDENT_CURRENT('ExperienceDetail')
							END
						ELSE --update
							BEGIN
								
								Update ExperienceDetail
									SET TotalYears=@TotalYears
								WHERE ExperiencesID=@ExperiencesID

							END


												
	-----------------Skills-------------------------------------------------------
   DECLARE @count INT =0,
           @Counter INT =0,
           @SkillDetailID INT =0,
     	   @PriorityLevel INT  =0,
     	   @UserID INT         = 2600

IF (SELECT COUNT(1) FROM @SkillTxn)>0

 BEGIN
								SELECT @SkillsID=SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID
								IF(@SkillsID=0)
									BEGIN
										INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )  
											VALUES (@ResumeID,@CompanyID ) 
										SET  @SkillsID=IDENT_CURRENT('ResumeSkills')							
									END


    IF Exists (Select 1 from @SkillTxn  WHERE (SkillDetailID <> 0 OR SkillDetailID IS NOT NULL)  AND (SkillID IS NOT NULL OR SkillID<>0) )
	    BEGIN		
					                	 
					UPDATE [dbo].SkillDetail
						SET SkillID = a.SkillID
							,[SkillLevelID] = a.SkillLevelID
							,[LastUsed]  = a.LastUsed
							,[YearsUsed] = a.YearsUsed
					FROM @SkillTxn a
						WHERE a.SkillDetailID <> 0  AND a.SkillDetailID IS NOT NULL
							AND a.SkillDetailID = SkillDetail.SkillDetailID
							AND (a.SkillID IS NOT NULL OR a.SkillID<>0)


    --           Declare @TempSkillDetails TABLE  
    --                   (
    --                   ID INT IDENTITY (1,1),
    --                   [SkillDetailID] [int] NULL,
	   --                [SkillID] [int] NULL,
	   --                [SkillLevelID] [int] NULL,
	   --                [LastUsed] [int] NULL,
	   --                [YearsUsed] [numeric](5, 2) NULL
    --                   )

    --      INSERT INTO  @TempSkillDetails
    --      SELECT * FROM @SkillTxn WHERE SkillDetailID <> 0  AND SkillDetailID IS NOT NULL
				--			AND SkillDetailID In (SELECT SkillDetailID from SkillDetail where SkillDetailID In (select SkillDetailID from @SkillTxn))
				--			AND (SkillID IS NOT NULL OR SkillID<>0)

    --   SET @count =(select count(*) from  @TempSkillDetails)
    --   SET @Counter=1

    --WHILE ( @Counter <=@count )
    --       BEGIN
    --                  SELECT @SkillDetailID=[SkillDetailID]
    --                     FROM @TempSkillDetails
    --                      WHERE ID=@Counter
                      
    --     			SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
    --     					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

    --     				IF(@SkillDetailID <> 0)
    --     				BEGIN
    --     					EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @UserID
    --     				END
    --     SET @Counter=@Counter+1
         
    --     END

END 
   IF Exists (Select 1 from @SkillTxn  WHERE (SkillDetailID = 0 OR SkillDetailID IS NULL)
							                 AND (SkillID IS NOT NULL OR SkillID<>0)
							                AND SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID) )
       BEGIN 

           DECLARE @OldSkillDetail INT =(SELECT top 1 SkillDetailID FROM [SkillDetail] order by 1 desc)

				INSERT INTO [dbo].[SkillDetail]
						   ([SkillID]
						   ,[SkillLevelID]
						   ,[LastUsed]
						   ,[YearsUsed]
						   ,[SkillsID]
						   ,[CompanyID])
					SELECT a.SkillID
							,a.SkillLevelID
							,a.LastUsed
							,a.YearsUsed
							,@SkillsID
							,@CompanyID
					FROM @SkillTxn a
						WHERE (a.SkillDetailID = 0 OR a.SkillDetailID IS NULL)
							AND (a.SkillID IS NOT NULL OR a.SkillID<>0)
							AND a.SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID)

           DECLARE @NewSkillDetail INT =0

           SET  @NewSkillDetail=IDENT_CURRENT('SkillDetail')



                      Declare @TempSkillDetail TABLE 
                            (
                            ID INT IDENTITY (1,1),
                            [SkillDetailID] [int] NULL,
           	             [SkillID] [int] NULL,
           	             [SkillLevelID] [int] NULL,
           	             [LastUsed] [int] NULL,
           	             [YearsUsed] [numeric](5, 2) NULL
                            )
           
           				 INSERT INTO @TempSkillDetail
           				 SELECT SkillDetailID
						         ,SkillID
           					    ,SkillLevelID
           					    ,LastUsed
           					    ,YearsUsed
           					FROM SkillDetail WHERE SkillDetailID BETWEEN @OldSkillDetail AND @NewSkillDetail
           
				  SET @count= (select count(*) from  @TempSkillDetail)
				  SET @Counter=1


           WHILE ( @Counter <=@count )
                      BEGIN                    
                                 SELECT @SkillDetailID=[SkillDetailID]
                                    FROM @TempSkillDetail
                                     WHERE ID=@Counter
                                 
                    			SET @PriorityLevel =( SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
                    					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

								IF @PriorityLevel IS NULL 
										BEGIN 
										SET @PriorityLevel =1
										END 
                             
                    				IF(@SkillDetailID <> 0)
                    				BEGIN
                    					EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @UserID
                    				END

                    SET @Counter=@Counter+1   
	    
         END
      END
    END 
 END
END

    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

