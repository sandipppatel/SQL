
CREATE PROCEDURE[Usp_SC_U_Comm_MemberProfile]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 11-Jan-2023
-- Description	: Update Member Profile
-- Revised By   : Aravindhan
-- EXEC command	: Usp_SC_U_Comm_MemberProfile

-- ============================================
 @FirstName VARCHAR(50) = NULL 
,@MiddleName VARCHAR(100) = NULL
,@LastName VARCHAR(50) = NULL
,@Phone VARCHAR(15) = NULL 
,@JobTitleText VARCHAR(100) = NULL
,@DepartmentID INT = 0
,@Location VARCHAR(100)
,@ProfessionalGoals VARCHAR(1000)
,@Hobbies VARCHAR(1000)
,@CommunityMemberID INT = 0


AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;             	 
		--BEGIN TRANSACTION;	    		
	    
		--------- Basic Profile-----
		DECLARE @JobTitleID INT = 0;
		 IF @JobTitleText IS NOT NULL
                        AND @JobTitleText <> ''
                         BEGIN
                             EXEC Usp_SC_IU_Comm_JobTitleMaster
                                  @JobTitleID OUTPUT,
                                  @JobTitleText;
                         END;

		IF EXISTS (SELECT 1 FROM CommunityMemberProfile WITH(NOLOCK) WHERE CommunityMemberID=@CommunityMemberID)			
		    BEGIN
				UPDATE 	[dbo].[CommunityMemberProfile] SET
				    [FirstName] = @FirstName
				   ,[LastName] = @LastName
				  -- ,[Title]		= @JobTitleText	   
				   ,[Location] = @Location
				   ,[ModifiedDate] = GETDATE()		  
				   ,[PhoneNo] = @Phone		  
				   ,[MiddleName] = @MiddleName
				    where CommunityMemberID=@CommunityMemberID
			END	
			IF EXISTS (SELECT 1 FROM CommunityMemberConfiguration WITH(NOLOCK) WHERE CommunityMemberID=@CommunityMemberID)
			 BEGIN
				 UPDATE CommunityMemberConfiguration SET
				 ProfessionalGoals = @ProfessionalGoals,
				 Hobbies = @Hobbies
				 where CommunityMemberID=@CommunityMemberID
			   END	
				
		   ELSE
		   BEGIN
				INSERT INTO [dbo].[CommunityMemberConfiguration]                  
            ([CommunityMemberID]
			,[ProfessionalGoals]
           ,[Hobbies]
           ,[HideFirstDayChecklist]           
           ,[NotifyOnCommunityMessages]
           ,[NotifyOnCommunityCalendarReminders]
           ,[NotifyOnNewRequestRoles]
           ,[NotifyOnNewRequestHiring]
           ,[NotifyOnNewRequestEvent]
           ,[NotifyOnNewRequestCommunity]
           ,[NotifyOnHiringProcessSubmission]
           ,[NotifyOnHiringProcessInterview]
           ,[NotifyOnHiringProcessHired])
		    VALUES
           (
			@CommunityMemberID		          
           ,@ProfessionalGoals
           ,@Hobbies
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   ,0
		   )
	
		   END	
		  IF EXISTS (SELECT 1 FROM CommunityMemberDepartment WITH(NOLOCK) WHERE CommunityMemberID=@CommunityMemberID)			
			BEGIN
				UPDATE 	CommunityMemberDepartment SET
					CommunityDepartmentID = @DepartmentID				 
					where CommunityMemberID=@CommunityMemberID
			END	
		 ELSE
		   BEGIN
		   INSERT INTO [dbo].[CommunityMemberDepartment]
           ([CommunityMemberID]
           ,[CommunityDepartmentID])
		    VALUES
           (@CommunityMemberID
           ,@DepartmentID)
	       END      
		   
		   
		  IF EXISTS (SELECT 1 FROM CommunityMemberJobTitle WITH(NOLOCK) WHERE CommunityMemberID=@CommunityMemberID)			
			BEGIN
				UPDATE 	[CommunityMemberJobTitle] SET
					CommunityJobTitleID = @JobTitleID				 
					where CommunityMemberID=@CommunityMemberID
			END	
		 ELSE
		   BEGIN
		  INSERT INTO [dbo].[CommunityMemberJobTitle]
           ([CommunityMemberID]
           ,[CommunityJobTitleID]
           ,[CommunityJobTitleName])
		 VALUES
           (@CommunityMemberID
           ,@JobTitleID
		   ,@JobTitleText)
	       END  
                             	
	--	COMMIT TRANSACTION;	

	SELECT 1;
	SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END;

GO

