
CREATE PROCEDURE[Usp_SC_U_JobRequirementsForScore]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	21/04/2021
-- Description:	Get Job Requirements
-- EXEC Usp_SC_Get_JobRequirements 3762
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0,
@JobTitleText Varchar(30) = NULL,
@JobDescription VARCHAR(Max) = NULL,
@ZipCode INT = 0,
@JobCollectionID int = 0,
@Location      VARCHAR(200) = '',
@JAI decimal (5,2) = NULL,
@LAI decimal (5,2) = NULL,
@CreatedBy int = NULL,
@ClientID INT = NULL
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY

		   declare @JobTitleID int = 0;
		   declare @ZIPCodeID INT= 0;


		   IF (@JobTitleID=0 OR @JobTitleID=NULL) AND @JobTitleText IS NOT NULL AND @JobTitleText <> ''
             BEGIN
				EXEC Usp_SC_IU_JobTitleMaster
					@JobTitleID OUTPUT,
					@JobTitleText;
             END;

			 IF(@ZIPCodeID = 0 OR @ZIPCodeID IS NULL)
            BEGIN
                SELECT TOP 1 @ZIPCodeID = zipcodeid
                FROM zipcodemaster WITH (nolock)
                WHERE zipcode = RTRIM(LTRIM(@ZIPCode));
            END;

			  Update RequirementMaster 
			    set 
				  RequirementJobDescription = @JobDescription
			      ,JobTitleID=@JobTitleID
				where  
				  RequirementID  = @RequirementID 

			   update AddressMaster 
			   set 
			       ZIPCodeID =@ZIPCodeID 
               where AddressID=(select AddressID from RequirementLocation  WITH (nolock) where RequirementID =@RequirementID)	
			   
			   
			INSERT INTO JobCollectionLog(JObCollectionID,Client,JobTitle,Source,Location,ZipCode,JobDescription,IsActive,IsExpired,JVID,ExpirationDate,JobScrapingCompanyID,PAI,LAI,ScoreDate,CreatedDate,CreatedBy)
					SELECT JC.JObCollectionID,JC.Client,JC.JobTitle,JC.Source,JC.Location,JC.ZipCode,JC.JobDescription,JC.IsActive,JC.IsExpired,JC.JVID,JC.ExpirationDate,JC.JobScrapingCompanyID,JCS.PAI,JCS.LAI,JCS.ScoreDate,getdate(),@CreatedBy
					FROM JobCollection JC
					LEFT JOIN JobCollectionScore JCS on JC.JobCollectionID = JCS.JobCollectionID			
					WHERE JC.JObCollectionID = @JobCollectionID

			UPDATE [JobCollection]
				SET			  
				[JobTitle] = RTRIM(LTRIM(@JobTitleText)),
				[JobDescription] = RTRIM(LTRIM(@JobDescription)),
				[Location] = @Location,
				[ZipCode] = @ZipCode,
				[IsActive] = 1,
				[CreatedDate] = GETDATE()
				WHERE 
					JobCollectionID = @JobCollectionID
           select 1
		    EXEC Usp_SC_IU_JobCollectionScore @JobCollectionID, @JAI,@LAI,@CreatedBy,@ClientID,1
			
            END TRY
         BEGIN CATCH
		   select 0
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

