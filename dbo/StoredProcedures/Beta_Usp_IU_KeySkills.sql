CREATE PROCEDURE [Beta_Usp_IU_KeySkills]
 -- =============================================  
 -- Author: Kruti Tur  
 -- Create date : 05-FEB-2024  
 -- Description : Insert or update KeySkills on candidate page - 10096  
 /*Parameters : Exec [Beta_Usp_IU_KeySkills] @ID = 123 */  
 -- =============================================  
 @CandidateID INT = 0,  
 @Name VARCHAR(100) = null,  
 @CurrentLocation VARCHAR(255) = null,  
 @LastAssignment VARCHAR(500) = null,  
 @TentativeEndofAssignmentDate varchar(100) = null ,  
 @WorkAuthorizationStatus VARCHAR(100) = null,  
 @WorkhistorywithRangam VARCHAR(255) = null ,  
 @OverallYearsofExperience VARCHAR(55) = null,  
 @SkillsSummary VARCHAR(MAX) = null,  
 @TravelPreference VARCHAR(100) = null,  
 @CompensationRange VARCHAR(100) = null,  
 @TargetedRole VARCHAR(200) = null,  
 @CurrentJobSearchStatus VARCHAR(100) = null,  
 @Club VARCHAR(200) = null,  
 @PayRate VARCHAR(100) = null,--decimal(18,2) = null,  
 @UserID int = 0  
   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT =0 
  IF(@CandidateID >0) 
  BEGIN
	IF NOT EXISTS (SELECT 1 FROM [dbo].KeySkills WITH(NOLOCK) WHERE CandidateID =		@CandidateID)  
  
    BEGIN   ------------  Insert   
     INSERT INTO [dbo].KeySkills (CandidateID,Name,  
		CurrentLocation,  
		LastAssignment,  
        TentativeEndofAssignmentDate,  
        WorkAuthorizationStatus,  
		WorkhistorywithRangam,   
		OverallYearsofExperience,   
		SkillsSummary,  
        TravelPreference,  
        CompensationRange,  
        TargetedRole,   
		CurrentJobSearchStatus,  
        Club,  
        PayRate,  
        CreatedBy,  
        CreatedDate  
         )  
      VALUES (  
		@CandidateID,  
		@Name,  
		@CurrentLocation,  
		@LastAssignment,  
		@TentativeEndofAssignmentDate,  
		@WorkAuthorizationStatus,  
		@WorkhistorywithRangam,  
		@OverallYearsofExperience,  
		@SkillsSummary,  
		@TravelPreference,  
		@CompensationRange,  
		@TargetedRole,  
		@CurrentJobSearchStatus,  
		@Club,  
		@PayRate,  
		@UserID,  
		GETDATE()  
		)   
		SET @ID = IDENT_CURRENT('CountryMaster')  
            
		END  
   ELSE  
		BEGIN  
		UPDATE [dbo].KeySkills  
        SET Name = @Name  
        ,CurrentLocation = @CurrentLocation  
      ,LastAssignment = @LastAssignment  
      ,TentativeEndofAssignmentDate = @TentativeEndofAssignmentDate  
      ,WorkAuthorizationStatus = @WorkAuthorizationStatus  
      ,WorkhistorywithRangam = @WorkhistorywithRangam  
      ,OverallYearsofExperience = @OverallYearsofExperience  
      ,SkillsSummary = @SkillsSummary  
      ,TravelPreference = @TravelPreference  
      ,CompensationRange = @CompensationRange  
      ,TargetedRole = @TargetedRole  
      ,CurrentJobSearchStatus = @CurrentJobSearchStatus  
      ,Club = @Club  
      ,PayRate = @PayRate  
      ,UpdatedBy = @UserID  
      ,UpdatedDate = GETDATE()  
      WHERE CandidateID= @CandidateID  
        
      SET @ID = @CandidateID  
    END
	END
       
   SELECT @ID  
 END TRY  
 BEGIN CATCH  
  -- Handle errors if needed  
 END CATCH  
END

GO

