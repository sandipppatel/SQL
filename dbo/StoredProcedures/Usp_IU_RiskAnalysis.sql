
CREATE PROCEDURE [Usp_IU_RiskAnalysis]
	-- =============================================
	-- Author: Riyaz
	-- Create date	: 05-05-2016
	-- Description	: Insert or update riskanalysis and Cabmembertxn
	/*Parameters	: Exec [Usp_IU_RiskAnalsis] 
*/

	-- =============================================
	@RiskAnalyisID INT = 0
	,@FeedbackID INT=0
	,@UserID INT=0
	,@Implementation INT=0
	,@UnitTesting INT=0
	,@RegressionTesting INT=0
	,@Migration INT=0
	,@RiskAnalysisComment  VARCHAR(MAX)=''
	,@NumberOfTeamMembers INT = 1
	,@ExpectedStartDate datetime = NULL
	,@ExpectedEndDate datetime = NULL
	,@ExpectedGoLiveDate datetime = NULL
    ,@FeedbackStatusID INT=0	
	,@ActualReleaseDate datetime = NULL
	,@Comments VARCHAR(MAX)=''
	,@IsReleaseOnTime BIT = 1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF(@RiskAnalyisID=0)
			BEGIN								
						INSERT INTO RiskAnalysis ( 
												   Implementation
												  ,UnitTesting,
												  RegressionTesting,
												  Migration,
												  RiskAnalysisComment,
												  FeedbackID,
												  FeedbackStatusID,
												  UserID,
												  NumberOfTeamMembers,
												  ExpectedStartDate,
												  ExpectedEndDate,
												  ExpectedGoLiveDate,
												  ActualReleaseDate,
												  Comments,
												  IsReleaseOnTime)
										VALUES
												  (
												  @Implementation,
												    @UnitTesting,
												   @RegressionTesting,
												   @Migration,
												   isnull(@RiskAnalysisComment,''),
												   @FeedbackID,
												   @FeedbackStatusID,
												   @UserID,
												   @NumberOfTeamMembers,
												   @ExpectedStartDate,
												   @ExpectedEndDate,
												   @ExpectedGoLiveDate,
												   @ActualReleaseDate,
												   @Comments,
												   @IsReleaseOnTime)								
							SET @RiskAnalyisID = IDENT_CURRENT('RiskAnalysis')						
						SELECT @RiskAnalyisID
			END
		ELSE
			BEGIN					
				UPDATE RiskAnalysis 
					SET	Implementation = @Implementation,
						UnitTesting = @UnitTesting,
						RegressionTesting = @RegressionTesting,
						Migration = @Migration,
						RiskAnalysisComment = isnull(@RiskAnalysisComment,''),
						FeedbackStatusID = @FeedbackStatusID,
						UserID = @UserID,
						NumberOfTeamMembers = @NumberOfTeamMembers,
						ExpectedStartDate = @ExpectedStartDate,
						ExpectedEndDate = @ExpectedEndDate,
						ExpectedGoLiveDate = @ExpectedGoLiveDate,
						ActualReleaseDate = @ActualReleaseDate,
						Comments = @Comments,
						IsReleaseOnTime = @IsReleaseOnTime
					WHERE RiskAnalyisID = @RiskAnalyisID
			END

				UPDATE Feedback
					SET FeedbackStatusID = @FeedbackStatusID
				WHERE FeedbackID = @FeedbackID

				Insert into FeedbackCabStatusLog
								(FeedbackID
								,FeedbackStatusID
								,CreatedBy
								,CreatedDate)
					Values(@FeedbackID,@FeedbackStatusID,@UserID,GetDate())
			
			SELECT @RiskAnalyisID
				
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

