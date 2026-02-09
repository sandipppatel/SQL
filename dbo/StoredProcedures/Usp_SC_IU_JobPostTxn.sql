
CREATE PROCEDURE[Usp_SC_IU_JobPostTxn]
  -- =============================================
  -- Author	:Haresh Kyada
  -- Create date: 05/05/2022
  -- Description:	insert record into jobpost txn and map the requirement master and jobcollection record based on channel txn
  -- =============================================
	@TalentChannelID AS INT = NULL, 
	@RequirementID AS INT = NULL,
	@JobCollectionID AS INT = NULL,
	@UserID INT =0 
  AS
  BEGIN
	BEGIN TRY		
  		DECLARE @JobPostTxnID AS INT=0;
 		
		SELECT @JobPostTxnID=JobPostTxnID FROM JobPostTxn JPT WITH(NOLOCK) 
		WHERE JPT.RequirementID = @RequirementID 
		--AND JPT.JobCollectionID = @JobCollectionID 
		AND JPT.TalentChannelID=@TalentChannelID

		IF (ISNULL(@JobPostTxnID,0)=0 AND @TalentChannelID>0 AND @RequirementID>0  AND @JobCollectionID>0 AND @UserID>0 )
  			BEGIN	
  				BEGIN TRANSACTION;			
  				
					INSERT INTO [dbo].[JobPostTxn]
  						(RequirementID
  						,JobCollectionID
						,TalentChannelID
						,PostDate
						,CreatedBy						
						)
  					VALUES
  						(@RequirementID
  						,@JobCollectionID
						,@TalentChannelID
						,GETDATE()
						,@UserID)
  					SET @JobPostTxnID = IDENT_CURRENT('JobPostTxn');
  				
					

				COMMIT TRANSACTION;
  			END;  		
  		SELECT @JobPostTxnID;
  	END TRY
  	BEGIN CATCH
  	    IF @@TRANCOUNT > 0
  	        ROLLBACK TRANSACTION;
  	    EXEC uspErrorHandling;
  	END CATCH;
  END

GO

