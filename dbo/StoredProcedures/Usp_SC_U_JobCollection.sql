
CREATE PROCEDURE[Usp_SC_U_JobCollection]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	02-01-2022
-- Description:	Update Job .
-- exec Usp_SC_U_JobCollection 6715176,'Developer' , 'Project website ' , '546789','CN US 115201'
-- =============================================
@JobCollectionID int,
@JobTitle       VARCHAR(200) = '',
@JobDescription VARCHAR(MAX) = '',
@ZipCode       VARCHAR(200) = '',
@Location      VARCHAR(200) = '',
@JAI decimal (5,2) = NULL,
@LAI decimal (5,2) = NULL,
@CreatedBy int = NULL,
@ClientID INT = NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		BEGIN TRANSACTION;	
		
		--INSERT Lastest Jobcollection record INTO JobCollectionLog
		INSERT INTO JobCollectionLog(JObCollectionID,Client,JobTitle,Source,Location,ZipCode,JobDescription,IsActive,IsExpired,JVID,ExpirationDate,JobScrapingCompanyID,PAI,LAI,ScoreDate,CreatedDate,CreatedBy)
					SELECT JC.JObCollectionID,JC.Client,JC.JobTitle,JC.Source,JC.Location,JC.ZipCode,JC.JobDescription,JC.IsActive,JC.IsExpired,JC.JVID,JC.ExpirationDate,JC.JobScrapingCompanyID,JCS.PAI,JCS.LAI,JCS.ScoreDate,getdate(),@CreatedBy
					FROM JobCollection JC
					LEFT JOIN JobCollectionScore JCS on JC.JobCollectionID = JCS.JobCollectionID			
					WHERE JC.JObCollectionID = @JobCollectionID
			
             
		UPDATE [dbo].[JobCollection]
		SET			  
		[JobTitle] = RTRIM(LTRIM(@JobTitle)),
		[JobDescription] = RTRIM(LTRIM(@JobDescription)),
		[Location] = @Location,
		[ZipCode] = @ZipCode,
		[IsActive] = 1,
		[CreatedDate] = GETDATE()
		WHERE 
			JobCollectionID = @JobCollectionID

		COMMIT TRANSACTION;
		SET NOCOUNT OFF;

		
		EXEC Usp_SC_IU_JobCollectionScore @JobCollectionID, @JAI,@LAI,@CreatedBy,@ClientID,1
		
		


		--INSERT WHEN JOB EDITED 10 TIMES
		--EXEC Usp_SC_U_SubscriptionPlan_EmployerTxn @ClientID

		-- IF EXISTS (Select 1 from JobCollectionScore Where JobCollectionID =@JobCollectionID)
		-- BEGIN
		--		 UPDATE [dbo].[JobCollectionScore]					
		--		SET 
		--		[PAI] = @JAI
		--		,[LAI] =  @LAI
		--		,[ScoreDate] =  getdate()
		--		WHERE 
		--			JobCollectionID = @JobCollectionID
				
		-- END
		-- ELSE
		-- BEGIN
		--		INSERT INTO [dbo].[JobCollectionScore]
		--		   ([JobCollectionID]
		--		   ,[PAI]
		--		   ,[LAI]
		--		   ,[ScoreDate])
		--	 VALUES
		--		   (
		--				@JobCollectionID,
		--				@JAI,
		--				 @LAI,
		--				 getdate()
		--			)							
		--END
		--select @@ROWCOUNT
		
	END TRY
	BEGIN CATCH
	SELECT 0;
		EXEC dbo.Usperrorhandling;             
	END CATCH;
END;

GO

