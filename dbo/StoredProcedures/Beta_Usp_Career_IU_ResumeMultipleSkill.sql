CREATE PROCEDURE [Beta_Usp_Career_IU_ResumeMultipleSkill]
-- =============================================
-- Author : Shailesh Desai
-- Create date : 26-06-2019
-- Description : Insert/update Candidate Resume Multiple Skill
-- =============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       09 Nov 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 
-- =============================================
	-- Add the parameters for the stored procedure here		
	@CandidateID INT = 0	
	,@ResumeID INT = 0	
	,@CompanyID TINYINT=NULL
	,@SkillsID INT = 0
	,@Skills CandidateSkillsType READONLY		
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
					
		IF (@CandidateID <> 0)
			BEGIN

			IF (@ResumeID = 0 or @ResumeID is null)
				BEGIN
					SELECT @ResumeID = ResumeID
					FROM CandidateResume  WITH(NOLOCK)
					WHERE CandidateID = @CandidateID
				END

			IF (@ResumeID <> 0 AND (SELECT Count(1) FROM @Skills)>0)
				BEGIN
				   DECLARE @count INT =0,
					   @Counter INT =0,
					   @SkillDetailID INT =0,
     				   @PriorityLevel INT  =0,
     				   @UserID INT         = 2176

			IF (SELECT Count(1) FROM @Skills)>0
			 BEGIN
								SELECT @SkillsID= SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID
								IF(@SkillsID=0)
									BEGIN
										INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )  
											VALUES (@ResumeID,@CompanyID ) 
										SET  @SkillsID=IDENT_CURRENT('ResumeSkills')							
									END

				IF Exists (Select 1 from @Skills  WHERE (SkillDetailID <> 0 OR SkillDetailID IS NOT NULL)  AND (SkillID IS NOT NULL OR SkillID<>0) )
				   BEGIN		
					                	 
								UPDATE [dbo].SkillDetail
									SET SkillID = a.SkillID
										,[SkillLevelID] = a.SkillLevelID
										,[LastUsed]  = a.LastUsed
										,[YearsUsed] = a.YearsUsed
								FROM @Skills a
									WHERE a.SkillDetailID <> 0  AND a.SkillDetailID IS NOT NULL
										AND a.SkillDetailID = SkillDetail.SkillDetailID
										AND (a.SkillID IS NOT NULL OR a.SkillID<>0)


				--	  IF OBJECT_ID(N'tempdb..#TempSkillDetails') IS NOT NULL
				--		  DROP TABLE #TempSkillDetails 
				--				   CREATE TABLE #TempSkillDetails 
				--				   (
				--				   ID INT IDENTITY (1,1),
				--				   [SkillDetailID] [int] NULL,
				--				   [SkillID] [int] NULL,
				--				   [SkillLevelID] [int] NULL,
				--				   [LastUsed] [int] NULL,
				--				   [YearsUsed] [numeric](5, 2) NULL
				--				   )

				--	  INSERT INTO  #TempSkillDetails
				--	  SELECT * FROM @Skills WHERE SkillDetailID <> 0  AND SkillDetailID IS NOT NULL
				--						AND SkillDetailID In (SELECT SkillDetailID from SkillDetail where SkillDetailID In (select SkillDetailID from @Skills))
				--						AND (SkillID IS NOT NULL OR SkillID<>0)

				--   SET @count =(select count(*) from  #TempSkillDetails)
				--   SET @Counter=1

				--WHILE ( @Counter <=@count )
				--	   BEGIN
				--				  SELECT @SkillDetailID=[SkillDetailID]
				--					 FROM #TempSkillDetails
				--					  WHERE ID=@Counter
                      
    --     						SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
    --     								WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

    --     							IF(@SkillDetailID <> 0)
    --     							BEGIN
    --     								EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @UserID
    --     							END
				--	 SET @Counter=@Counter+1
         
				--	 END

			END 
			   IF Exists (Select 1 from @Skills  WHERE (SkillDetailID = 0 OR SkillDetailID IS NULL)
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
								FROM @Skills a
									WHERE (a.SkillDetailID = 0 OR a.SkillDetailID IS NULL)
										AND (a.SkillID IS NOT NULL OR a.SkillID<>0)
										AND a.SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID)

					   DECLARE @NewSkillDetail INT =0

					   SET  @NewSkillDetail=IDENT_CURRENT('SkillDetail')


						   IF OBJECT_ID(N'tempdb..#TempSkillDetail') IS NOT NULL
							   DROP TABLE #TempSkillDetail 
										CREATE TABLE #TempSkillDetail 
										(
										ID INT IDENTITY (1,1),
										[SkillDetailID] [int] NULL,
           							 [SkillID] [int] NULL,
           							 [SkillLevelID] [int] NULL,
           							 [LastUsed] [int] NULL,
           							 [YearsUsed] [numeric](5, 2) NULL
										)
           
           							 INSERT INTO #TempSkillDetail
           							 SELECT SkillDetailID
											 ,SkillID
           									,SkillLevelID
           									,LastUsed
           									,YearsUsed
           								FROM SkillDetail WHERE SkillDetailID BETWEEN @OldSkillDetail AND @NewSkillDetail
           
							  SET @count= (select count(*) from  #TempSkillDetail)
							  SET @Counter=1


					   WHILE ( @Counter <=@count )
								  BEGIN                    
											 SELECT @SkillDetailID=[SkillDetailID]
												FROM #TempSkillDetail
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
					--End of Skill
			END
			
		
			SELECT @CandidateID
		
	END TRY
	
	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

