CREATE PROCEDURE [Beta_usp_IU_Candidate_AdditionalInfo_Tab]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 22/11/2017
	-- Description	: Insert CandidateAdditionalInfo 
	-- Parameters	: Exec [usp_IU_Candidate_AdditionalInfo_Tab] 
-- =============================================
-- Add the parameters for the stored procedure here
@CandidateID INT=0
,@Flags VARCHAR(500)=NULL
,@FlagComment VARCHAR(500)=NULL	
,@AvailablityDate DATETIME=NULL
,@AvailableWithIn VARCHAR(100)=NULL
,@Comment VARCHAR(200)=NULL
,@Relocation BIT=0
,@TravelID INT=0		
,@Cities VARCHAR(MAX) = NULL
,@States VARCHAR(MAX) = NULL

,@CandidateReferredByID INT = 0
,@ReferredName VARCHAR(250)  = NULL
,@ReferredEmail VARCHAR(250) = NULL
,@ReferredPhone VARCHAR(15) = NULL
,@ReferredRelationship VARCHAR(50) = NULL 
,@ClientID INT = 0
,@IsRCIEmployee BIT = 0
,@CreatedOrModifiedBy INT=0
,@CompanyID TINYINT=NULL
,@CandidateJobLocationID INT = 0
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	--update CandidateMaster-Relocation
	IF(@CandidateID<>0)
		BEGIN

			--update releocation info for candidate
			IF @CandidateJobLocationID IS NOT Null OR @CandidateJobLocationID > 0 
			BEGIN
			EXEC [dbo].[Beta_usp_IU_CandidatePreferredJobLocation] @CandidateJobLocationID = @CandidateJobLocationID  
					, @CandidateID =@CandidateID
			END;

			UPDATE [dbo].[CandidateMaster]
				SET Relocation=@Relocation
				WHERE  CandidateID =@CandidateID 

			--Candidate Flags
			DECLARE @tblFlagType TABLE(rowId INT,FlagID INT)

			INSERT INTO @tblFlagType
				SELECT * FROM DelimitedSplit8K(@Flags, ',')
			
			DELETE FROM @tblFlagType 
				WHERE FlagID =0 OR FlagID IS NULL
			
			DELETE FROM CandidateFlag WHERE CandidateID = @CandidateID 
				AND FlagID<>12 ---for RCI flag we are not displaying UI & handled in background so no need to delete/update this flag 
				AND FlagID NOT IN(SELECT FlagID FROM @tblFlagType)
			
			INSERT INTO CandidateFlag(CandidateID,FlagID,Comment,CompanyID,UserId)
				SELECT @CandidateID
				,FlagID
				,ISNULL(@FlagComment,NULL)
				,@CompanyID
				,CASE WHEN @CreatedOrModifiedBy=0 THEN NULL ELSE @CreatedOrModifiedBy END --added for updated userID who set the flag for candidate profile
				FROM @tblFlagType 
				WHERE FlagID 
					NOT IN (SELECT FlagID from CandidateFlag WITH(NOLOCK)
						WHERE CandidateID=@CandidateID)

			 IF EXISTS(Select 1 from @tblFlagType 
				WHERE FlagID  in (25,26))
				BEGIN
				    DECLARE @Email   VARCHAR(255)	 = NULL,
						  @Mobile  VARCHAR(15)	 = NULL; 
				    Select @Email = Email, @Mobile= Mobile from vw_CandidateBasicSearch where CandidateID = @CandidateID;
				    EXEC dbo.Usp_CandidateMigrateToSA @CandidateID = @CandidateID, @Email = @Email, @Mobile = @Mobile;
				END	    
			
			UPDATE CandidateFlag  
				SET Comment=@FlagComment
			WHERE CandidateID=@CandidateID AND FlagID IN(2,3,5,8,9,11)
        
			--End of Flags


			--add/update CandidateAvailability
			Exec dbo.Beta_usp_IU_Candidate_Availability 
				 @AvailablityDate
				,@AvailableWithIn
				,@Comment
				,@CandidateID
				,@CompanyID
			
			--add/update CandidateTravel
			Exec [dbo].[Beta_usp_IU_Candidate_Travel]
				@TravelID 
				,@CandidateID 
				,@CompanyID

			--add/update CandidateRelocation
			Exec [dbo].[Beta_usp_IU_Candidate_Relocation]
				@CandidateID 
				,@Cities 
				,@States
				,0
				,@Relocation
				,@CompanyID 

			--refferal info 
			IF (@ReferredName IS NOT NULL OR @ReferredEmail  IS NOT NULL OR @ReferredPhone  IS NOT NULL)
				BEGIN 
					IF NOT EXISTS ( SELECT 1 FROM CandidateReferral WITH (NOLOCK) WHERE CandidateReferredByID = @CandidateReferredByID 
							AND CandidateID = @CandidateID  
						)
						BEGIN
							INSERT INTO [dbo].[CandidateReferral]
								([CandidateID]
								,[ReferredName]
								,[ReferredEmail]
								,[ReferredPhone]
								,[ReferredRelationship]
								,[ClientID]
								,[IsRCIEmployee]
								,CompanyID
								)
							VALUES
								(@CandidateID
								,@ReferredName
								,@ReferredEmail
								,REPLACE(@ReferredPhone,'-','')
								,@ReferredRelationship
								,CASE WHEN @ClientID=0 THEN NULL ELSE @ClientID END
								,@IsRCIEmployee
								,@CompanyID
								)
						END
					ELSE
						BEGIN
							UPDATE [dbo].[CandidateReferral]
							  SET [CandidateID] = @CandidateID
								,[ReferredName] = @ReferredName
								,[ReferredEmail] = @ReferredEmail
								,[ReferredPhone] = REPLACE(@ReferredPhone,'-','')
								,[ReferredRelationship] = @ReferredRelationship
								,[ClientID] = CASE WHEN @ClientID=0 THEN NULL ELSE @ClientID END
								,[IsRCIEmployee] = @IsRCIEmployee
								,CompanyID=@CompanyID
							WHERE  CandidateReferredByID = @CandidateReferredByID and CandidateID = @CandidateID  
						END
				END
			ELSE
				BEGIN
				    DELETE FROM CandidateReferral  
						WHERE CandidateID = @CandidateID  
			    END
		END	
	SELECT @CandidateID
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling		
	END CATCH;
END

GO

