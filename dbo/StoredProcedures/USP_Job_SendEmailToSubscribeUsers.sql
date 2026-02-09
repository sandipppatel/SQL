CREATE PROCEDURE [USP_Job_SendEmailToSubscribeUsers]
-- =============================================
-- Author:		Sandip Patel.
-- Create date: 04/Feb/2021
-- Description: Send Email To subscribe user for client (BMS,J&J,Pfizer) Score > 85.
-- Parameters	:	Exec [USP_Job_SendEmailToSubscribeUsers]
/*
Select * from ClientMaster WITH(NOLOCK) Where ClientName like '%ab%'
191	AbbVie Inc.

Select * from ClientMaster WITH(NOLOCK) Where ClientName like '%JPMC%'
254	JPMC

Select * from Client WITH(NOLOCK) Where ShortName = 'bms'
Select * from Client WITH(NOLOCK) Where ShortName = 'bms'
153	Bristol-Myers Squibb

Select * from ClientMaster WITH(NOLOCK) Where ClientName Like 'j%'
39	Johnson & Johnson
218	JNJ SOW
236	JNJ
87  Novartis
Select * from ClientMaster WITH(NOLOCK) Where ShortName = 'Pfz'
106	PFIZER
227	Pfizer (RCI)

Select Stuff((
Select '; '+ UserEmail FROM UserMaster UM WITH (NOLOCK) where UM.Userid in (2,1506)
for xml path('')),1,1,'')

Select   UserEmail from ClientHolding CH WITH(NOLOCK)
INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = CH.AccountManagerID 
 Where ClientID = 153
*/
-- =============================================

AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
		   
		   IF OBJECT_ID('tempdb..#CList') IS NOT NULL
                 BEGIN
                     DROP TABLE #CList;
                 END;

		   DECLARE @m int = 1 , @x int =0, @CCto Varchar(200) = '', @score int = 85
		   
		   Select @CCto = 'deepali@rangam.com;krupamehta@rangam.com';
		   --Stuff((
			-- Select '; '+ UserEmail FROM UserMaster UM WITH (NOLOCK) where UM.Userid in (2,1506)
			 --for xml path('')),1,1,'')



		   Select ROW_number() OVER(Order BY ClientID ) SNo, ClientID, ClientName INTO #CList from ClientMaster WITH(NOLOCK) Where ClientID  in (153, 227, 39, 87, 191)
		   Select @x = Count(1) from #CList

		   While @m <= @x
		   BEGIN

			  DECLARE @time TIME= CAST(GETDATE() AS TIME), @Posttime TIME= DATEADD(MINUTE, -15, GETDATE()), @SAClientID INT= 0, @Company VARCHAR(510)= '', @EmailTo VARCHAR(500)= '', @JAIScore INT= 0, @LAIScore INT= 0, @NoofJobs INT= 0, @jobCollectionBody VARCHAR(MAX)= '', @jobCollectionMainBody VARCHAR(MAX)= '', @BodyTitle VARCHAR(500)= '',  @CID INT = 0, @CName Varchar(100) = '';

		 
			  Select @CID = ClientID, @CName = ClientName from #CList where SNo = @m
			   
			  ---- Send email to Client - Account Manager and CC for Nish and larry.
			  SET @EmailTo = 'nish@rangam.com;hetal@rangam.com;geetanjali@rangam.com;larry@rangam.com' -- 
			  ---'deepali@rangam.com;sandippatel@rangam.com;mehulprajapati@rangam.com'
			  --'nish@rangam.com;hetal@rangam.com;geetanjali@rangam.com;larry@rangam.com' -- 'deepali@rangam.com;sandippatel@rangam.com;' ---'deepali@rangam.com;haresh@rangam.com;sandippatel@rangam.com;vishmay@rangam.com'
--			  Select   @EmailTo = UserEmail from ClientHolding CH WITH(NOLOCK)
--INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = CH.AccountManagerID 
-- Where ClientID = @CID

			  SELECT @jobCollectionBody = TemplateFile
			  FROM TemplateMaster WITH (NOLOCK)
			  WHERE TemplateID = 112;

			  SELECT @jobCollectionMainBody = TemplateFile,
				    @BodyTitle = REPLACE(TemplateTitle, '#ClientName#', @CName)
			  FROM TemplateMaster WITH (NOLOCK)
			  WHERE TemplateID = 111;
		    



			  IF OBJECT_ID('tempdb..#TempJobs') IS NOT NULL
				 BEGIN
					DROP TABLE #TempJobs;
				 END;
			  CREATE TABLE #TempJobs
					   (SrNo INT, RequirementID INT,
					   ClientID INT,
					   TAI decimal(5,2), 
					   AAI decimal(5,2),
					   NoofJobs INT )

              
			  INSERT INTO #TempJobs(SrNo , RequirementID ,ClientID ,TAI ,AAI ,NoofJobs )
			   SELECT top 25 ROW_NUMBER() OVER(ORDER BY AAI DESC,TAI DESC,RM.RequirementID  ) SrNo,
				    RM.RequirementID,
				    RM.ClientID AS ClientID,
				    TAI , 
				    AAI ,
				    Count(1) Over() NoofJobs
			  
			  FROM RequirementMaster RM WITH (NOLOCK)
				    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID 
				    INNER JOIN RequirementIndicator RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID 
			  WHERE RST.Statusid  in (1,6,11)and RM.ClientID = @CID
				AND RI.TAI >= @score  and AAI >= @score
				ORDER BY AAI DESC,
					 TAI DESC,
					 RM.RequirementID ;

		DECLARE @Mm INT= 1, @Mx INT= 0, @WebSiteUrl VARCHAR(150)= '';

			  SELECT @WebSiteUrl = 'https://www.rangam.com/jobs/jobdetails/'
			   

			  DECLARE @CreateJobBody VARCHAR(MAX)= '';
            
		  --Select * from #TempJobs

			 IF EXISTS(Select 1 from #TempJobs)
			  BEGIN

			  SELECT @Mx = MAX(SrNo) FROM #TempJobs;
			  WHILE @Mm <= @Mx
				 BEGIN
					SELECT @CreateJobBody = CONCAT(@CreateJobBody, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(@jobCollectionBody, '#JobTitle#', JT.JobTitleText), '#JobLocation#', AD.MainAddress), '#JobDescription#', CONCAT(CONVERT( VARCHAR(200), RM.RequirementJobDescription), ' ', '<a href="'+@WebSiteUrl+CAST(RM.RequirementID AS VARCHAR(15))+'" target="_blank" rel="noopener">More... 
    </a>')), '#JAIScore#', CAST(t.AAI AS VARCHAR(5))), '#LAIScore#', CAST(t.TAI AS VARCHAR(5))))
					FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN #TempJobs T ON T.RequirementID = RM.RequirementID
						INNER JOIN JobTitleMaster JT WITH(NOLOCK) ON RM.JobtitleID = JT.JobtitleID
						INNER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
						INNER JOIN [dbo].[Beta_vw_AddressDetail] AD WITH(NOLOCK) ON RL.AddressID = AD.AddressID
					  WHERE T.SrNo = @Mm;

					SET @mm = @Mm + 1;
				 END;

				 SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#EmailBody#', @CreateJobBody);
			 END
			ELSE 
			 BEGIN
				 SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#EmailBody#', 'No record(s) found for ' + @CName + ' having JAI & LAI > 85');
			 END


			 
		   

			   --SELECT 1,
		--                             @EmailTo,
		--                             @BodyTitle,
		--                             @jobCollectionMainBody,
		--                             GETDATE(),
		--                             1,
		--                             NULL,
		--                             1,
		--                             1,
		--                             1,
		--                             0;
		
			    
				 BEGIN
				 --Select @jobCollectionMainBody
					DECLARE @ID INT= 0;
					INSERT INTO EmailToCandidate
					(FromEmailID,
					 EmailTo,
					 EmailSubject,
					 EmailBody,
					 EmailSentDate,
					 EmailSentTypeID,
					 RequirementID,
					 UserID,
					 CompanyID
					)
						  SELECT 1,
							    @EmailTo,
							    @BodyTitle,
							    @jobCollectionMainBody,
							    GETDATE(),
							    1,
							    NULL,
							    1,
							    1;

					SET @ID = IDENT_CURRENT('EmailToCandidate');
					EXEC [dbo].[usp_IU_Replica_EmailToCandidate]
						@ID;

				    --  CC Email 
				    
					INSERT INTO [dbo].[EmailToCandidateCC]
					   ( 
						  [EmailToCandidateID]
						 ,[CCTo]
						 ,[CompanyID]
					   )  
					   VALUES 
						(            
							 @ID 
							,RTRIM(LTRIM(@CCTo))
							,1
						) 

				    INSERT INTO [dbo].[Replica_EmailToCandidateCC]
					   ( 
						  [EmailToCandidateID]
						 ,[CCTo]
						 ,[CompanyID]
					   )  
					   VALUES 
						(            
							 @ID 
							,RTRIM(LTRIM(@CCTo))
							,1
						) 

						 


				 END;

			  
		   SET @m = @m +1
		   END;

			DROP TABLE #CList;
			DROP TABLE #TempJobs;   
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

