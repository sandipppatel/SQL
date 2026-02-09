

CREATE PROCEDURE [Beta_Usp_App_IU_CandidateJobPreferences]
-- =============================================
	-- Author       : SURBHI YADAV
	-- Create date	: 2/10/2021
	-- Description	: Insert/update Job Preferences
	-- Parameters	: Exec [Beta_Usp_App_IU_CandidateJobPreferences] 1,'0',2,12,0,5,NULL,'One week','SDJSGJGJD',1,1243162,1
-- =============================================
 @JobSearchPriorityID int=0
,@JobTypeIDs VARCHAR(MAX) = NULL

,@MinSalary NUMERIC(18,2)=0
,@MaxSalary NUMERIC(18,2)=0
,@IsNegotiable BIT= false
,@PayRateTypeID INT=0

,@AvailablityDate DATETIME= NULL
,@AvailableWithIn VARCHAR(100)= NULL
,@Comment VARCHAR(200)= NULL
,@Relocation bit = 0
,@CandidateID int = 0
,@CompanyID TINYINT=1	
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;

	IF(@JobSearchPriorityID <>0)		
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM [CandidateJobSearchPriority] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				BEGIN
				
					INSERT INTO [dbo].[CandidateJobSearchPriority]
						(JobSearchPriorityID
						,CandidateID
						,CompanyID 
						)  
					VALUES 
						(@JobSearchPriorityID
						,@CandidateID
						,@CompanyID 
						) 
				END
			ELSE
				BEGIN
				
					UPDATE  [dbo].[CandidateJobSearchPriority] 
							SET JobSearchPriorityID=@JobSearchPriorityID          
								,CompanyID=@CompanyID
						WHERE CandidateID=@CandidateID 	
				END
		END
	--update
	ELSE
		BEGIN
			DELETE [dbo].[CandidateJobSearchPriority] 
				WHERE CandidateID=@CandidateID 
		END	
		
		IF(NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				BEGIN
				INSERT INTO [dbo].CandidateMaster
						(Relocation
						,CandidateID
						,CompanyID 
						)  
					VALUES 
						(@Relocation
						,@CandidateID
						,@CompanyID 
						) 
				 	
				END
			ELSE
				BEGIN
				UPDATE  [dbo].CandidateMaster 
							SET Relocation = @Relocation         
						WHERE CandidateID = @CandidateID
				
				END
		
		
		DECLARE @tblJobTypesType TABLE(rowId INT,JobTypeID INT)

        IF(@JobTypeIDs is not null or @JobTypeIDs!='')
		BEGIN
			INSERT INTO @tblJobTypesType
				SELECT * FROM DelimitedSplit8K(@JobTypeIDs, ',')

			DELETE FROM CandidateJobtypeTxn WHERE CandidateID=@CandidateID
				AND JobTypeID NOT IN (SELECT JobTypeID FROM @tblJobTypesType)
		
			INSERT INTO CandidateJobtypeTxn(CandidateID,JobTypeID,CompanyID)
				SELECT @CandidateID,JobTypeID ,@CompanyID 
					FROM @tblJobTypesType 
				WHERE JobTypeID NOT IN
					(SELECT JobTypeID FROM CandidateJobtypeTxn WHERE CandidateID=@CandidateID)
	END

	IF(@PayRateTypeID!=0)OR (@IsNegotiable=1)		
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM [CandidateSalary] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				BEGIN
					INSERT INTO [dbo].[CandidateSalary]
						( 
						MinSalary
						,MaxSalary
						,IsNegotiable
						,PayRateTypeID
						,CandidateID
						,CompanyID
						)  
					VALUES 
						(        
						 @MinSalary
						,@MaxSalary
						,@IsNegotiable
						,@PayRateTypeID
						,@CandidateID
						,@CompanyID
						) 
				END
			ELSE
				BEGIN
					UPDATE  [dbo].[CandidateSalary] 
					 SET 
						 MinSalary=@MinSalary
						,MaxSalary=@MaxSalary
						,IsNegotiable=@IsNegotiable
						,PayRateTypeID=@PayRateTypeID
						,CompanyID=@CompanyID
					 WHERE CandidateID=@CandidateID
				END
		END
	ELSE
		BEGIN
			DELETE [dbo].[CandidateSalary]
				WHERE CandidateID=@CandidateID
		END	

		IF(@CandidateID<>0)
		BEGIN
			IF((@AvailableWithIn IS NOT NULL AND @AvailableWithIn!='')
					OR (@AvailablityDate IS NOT NULL AND @AvailablityDate!=''))		
					--insert
				BEGIN
					IF( NOT EXISTS(SELECT 1 FROM [CandidateAvailability] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
						BEGIN
							INSERT INTO [dbo].[CandidateAvailability]
							( 
								AvailablityDate
								,AvailableWithIn
								,Comment
								,CandidateID
								,CompanyID
							)  
							VALUES 
							(            
								@AvailablityDate
								,RTRIM(LTRIM(@AvailableWithIn))
								,RTRIM(LTRIM(@Comment))
								,@CandidateID
								,@CompanyID
							) 
						END
					ELSE
						BEGIN
							UPDATE  [dbo].[CandidateAvailability] 
							SET AvailablityDate=@AvailablityDate
								,AvailableWithIn=RTRIM(LTRIM(@AvailableWithIn))
								,Comment=RTRIM(LTRIM(@Comment))
								,CompanyID=@CompanyID
							WHERE CandidateID = @CandidateID
						END
				END
			ELSE
				BEGIN
					DELETE [dbo].[CandidateAvailability] 
						WHERE CandidateID = @CandidateID
				END			
		END

		SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
                     FROM DBO.UDF_GetSPStatusAndMessage(1, 17);
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling;
             SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
             FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
	END CATCH;
END

GO

