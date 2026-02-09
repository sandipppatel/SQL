CREATE PROCEDURE [Beta_usp_Verify_AlternatePointOfContact_Notification] 
/*
Author		: Haresh Kyada
Created On	: 07/23/2021
Description	: notify consultants every six month to keep update or verify
*/
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 DECLARE @CompanyID TINYINT = 1
             DECLARE @EmailBody VARCHAR(MAX)= NULL;
             DECLARE @FromEmailID INT= 320 --rangam cares
             DECLARE @UserID INT=55

             DECLARE @Subject VARCHAR(250);
             
			 DECLARE @SourceProsUrl VARCHAR(500)= NULL;             
             SELECT @SourceProsUrl=KeyValue FROM AppConfig WHERE KeyText='SiteURL.Old' AND CompanyID = @CompanyID
			 
			 SELECT @EmailBody = ViewContent,@Subject=ViewName
                    FROM ViewMaster WITH (NOLOCK)
                    WHERE ViewPath = '/Views/MailTemplate/AlternalPointOfConact.cshtml'
                          AND CompanyID = @CompanyID;
			 

			DECLARE @Tbl as TABLE(RowNum INT identity
				,CandidateID INT
				,FirstName varchar(50)
				,Email varchar(255)
				,CheckDate datetime
				,BackgroundAndDrugCheckID INT
				,ContactName varchar(100)
				,ContactNumber varchar(20))
			
			INSERT INTO @Tbl(CandidateID,FirstName,Email,CheckDate,BackgroundAndDrugCheckID,ContactName,ContactNumber)
			SELECT S.CandidateID
			,CM.FirstName
			,CM.Email
			,DATEADD(Month,DateDiff(month,EmploymentStartDate,GETDAte()),EmploymentStartDate)
			,HBDC.BackgroundAndDrugCheckID
			,ContactName
			,ContactNumber
			FROM Selection S WITH (NOLOCK)
			inner join CandidateMaster CM with(nolock)
				on CM.CandidateID=S.CandidateID
			inner join requirementmaster RM with(nolock)
				on RM.requirementID=S.requirementID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
			LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
			LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID			
			INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
			INNER JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID
			INNER JOIN AlternatePointOfContact ALT WITH(NOLOCK) ON ALT.BackgroundAndDrugCheckID = HBDC.BackgroundAndDrugCheckID
			Inner join Employment E WITH(NOLOCK)
				ON E.EmploymentOATXNID=EOAT.EmploymentOATXNID
			LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 	
					) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID	AND destrank=1
			WHERE EPS.EmploymentProjectStatusMasterID IN (1,10,11)
			AND HSM.HiringStatusID = 2 
			AND (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate is null)
			and RM.clientID<>110
			AND (DateDiff(month,EmploymentStartDate,GETDAte())% 6 )=0
			AND DateDiff(month,EmploymentStartDate,GETDAte())>=6
			AND cast( DATEADD(Month,DateDiff(month,EmploymentStartDate,GETDAte()),EmploymentStartDate)  as date)=CAST(GETDATE() as date)
			order by DateDiff(month,EmploymentStartDate,GETDAte())  asc
			
			DECLARE @Min int =1,@Max int

			select @Max=RowNum FROM @Tbl
			WHILE(@min<=@max)
				BEGIN
					DECLARE @EmailText VARCHAR(MAX)
					DECLARE @SiteUrlIn VARCHAR(500)
					DECLARE @CandidateID int
					DECLARE @EmailTo VARCHAR(255)
					SET @EmailText = @EmailBody;

					SELECT @CandidateID=CandidateID
						,@EmailTo=Email
						,@EmailText=
							REPLACE(
								REPLACE(
									REPLACE(
										REPLACE(@EmailText,'#CandidateName#',ISNULL(FirstName,''))
									,'#ContactName#',ContactName)
								,'#ContactNumber#',ContactNumber)
							--,'#VerifyLink#',@SourceProsUrl+'Acknowledge/AlternatePointOfContact?key='+dbo.UrlEncode([dbo].[Encrypt]('bgcheckID='+LTRIM(RTRIM(STR(BackgroundAndDrugCheckID))),'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256)))
							--,'#VerifyLink#',@SourceProsUrl+'Acknowledge/AlternatePointOfContact?key='+[dbo].[AESEncrypt]('bgcheckID='+LTRIM(RTRIM(STR(BackgroundAndDrugCheckID)))))
							,'#VerifyLink#',@SourceProsUrl+'Acknowledge/AlternatePointOfContact?key='+dbo.UrlEncode([dbo].[AESEncrypt]('bgcheckID='+LTRIM(RTRIM(STR(BackgroundAndDrugCheckID))))))


					 FROM @Tbl WHERE rowNum=@min
					
                    select @EmailText,@EmailTo,@CandidateID,@Subject
     --               SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));
					--SET @EmailText = REPLACE(@EmailText, '#pageLink#', ISNULL(@SiteUrlIn, '#'));
                    
					EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
                          @FromEmailID = @FromEmailID,
                          @EmailTo = @EmailTo,
                          @EmailSubject = @Subject,
                          @EmailBody = @EmailText,
                          @EmailSentTypeID = 1,
                          @CandidateID = @CandidateID,
                          @RequirementID = 0,
                          @UserID = @UserID,
                          @EmailReceiveFromSvcID = 0,
                          @EmailStatusID = 0,
                          @IsInstantMail = 0,
                          @CompanyID = @CompanyID;

					SET @min=@min+1
				END
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

