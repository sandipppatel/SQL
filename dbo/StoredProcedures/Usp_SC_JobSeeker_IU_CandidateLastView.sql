  
CREATE PROCEDURE[Usp_SC_JobSeeker_IU_CandidateLastView]  
-- =============================================  
-- Author  : Vishakha Thorave  
-- Create date : 25 Nov 2022  
-- Description : Insert or Update Candidate job Last View  
--EXec Command  : Exec Usp_SC_JobSeeker_IU_CandidateLastView 12,3999  
-------------------------------------------------------------
/*
-------------------- UPDATE HISTORY ---------------------
        DATE         AUTHOR                DESCRIPTION
        ----------   -------------------   -----------------------
        15-Nov-2025  Haresh Kyada			added jobcollectionID for view jobs
*/
-- =============================================  
 @CandidateID INT= 0  
,@RequirementID INT = 0  
,@TalentChannelID INT=0  
AS  
BEGIN  
 SET NOCOUNT ON;      
      BEGIN TRY    
			DECLARE @JobCollectionID INT=0  
		  if(@TalentChannelID=0)  
		   BEGIN  
			SET @JobCollectionID=@RequirementID  
			SET @RequirementID=0  
		   END  

		    IF (@RequirementID = 0) SET @RequirementID = NULL;  
        IF (@JobCollectionID = 0) SET @JobCollectionID = NULL;  
		DECLARE @Exists INT;  

		 SELECT @Exists = COUNT(1)  
            FROM CandidateRequirementActivityTxn WITH (NOLOCK)  
            WHERE CandidateID = @CandidateID  
              AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)  
              AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0)  
			  and JobActivityTypeID = 4

        IF (@Exists = 0)  
            BEGIN  
				INSERT INTO CandidateRequirementActivityTxn(  
					  CandidateID  
				   ,RequirementID  
				   ,JobCollectionID 
				   ,JobActivityTypeID 				   
				   ,JobActivityDate  
				   ,CompanyID)  
				VALUES(  
					@CandidateID  
				   ,@RequirementID 
				   ,@JobCollectionID
				   ,4  
				   ,GETDATE(),  
				   1)  
				select IDENT_CURRENT('CandidateLastViewTxn')  
			END  
    ELSE  
		BEGIN 
			 UPDATE CandidateRequirementActivityTxn  
				   SET    JobActivityDate = GETDATE()  
					WHERE CandidateID = @CandidateID  
					  AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)  
					  AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0)  
					  and JobActivityTypeID = 4   

			  select @@rowcount;  
		END   
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH;  
    SET NOCOUNT OFF;  
END;

GO

