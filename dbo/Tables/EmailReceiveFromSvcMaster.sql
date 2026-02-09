CREATE TABLE [dbo].[EmailReceiveFromSvcMaster] (
    [EmailReceiveFromSvcID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailTo]               VARCHAR (MAX)    NOT NULL,
    [EmailFrom]             VARCHAR (255)    NOT NULL,
    [EmailSubject]          VARCHAR (MAX)    NULL,
    [EmailBody]             NVARCHAR (MAX)   NULL,
    [BodyType]              BIT              NOT NULL,
    [EmailActualDate]       DATETIME         NOT NULL,
    [EmailReceiveDate]      DATETIME         NULL,
    [EmailFolderID]         INT              NULL,
    [CompanyID]             INT              CONSTRAINT [DF_EmailReceiveFromSvcMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [FromEmailID]           INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [UserTypeID]            INT              NULL,
    [EmailBodyNew]          NVARCHAR (MAX)   NULL,
    CONSTRAINT [PK__EmailReceiveFrom] PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailReceiveFromSvcMaster_EmailFolderMaster] FOREIGN KEY ([EmailFolderID]) REFERENCES [dbo].[EmailFolderMaster] ([EmailFolderID]),
    CONSTRAINT [FK_EmailReceiveFromSvcMaster_FromEmailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailReceiveFromSvcMaster_CompanyID_FromEmailID]
    ON [dbo].[EmailReceiveFromSvcMaster]([CompanyID] ASC, [FromEmailID] ASC)
    INCLUDE([EmailReceiveFromSvcID], [EmailFrom], [EmailSubject], [EmailActualDate], [EmailReceiveDate], [EmailFolderID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[EmailReceiveFromSvcMaster]
    ([EmailTo] LANGUAGE 1033, [EmailFrom] LANGUAGE 1033, [EmailSubject] LANGUAGE 1033, [EmailBody] LANGUAGE 1033)
    KEY INDEX [PK__EmailReceiveFrom]
    ON ([EmailReceiveFromServiceCatalog], FILEGROUP [FG_SQLFullText]);


GO

CREATE TRIGGER [dbo].[Trg_CreateVNDLYRequirementFromClientEmail]
/*
Created By	: Nipul Parikh 
Created Date : 05/25/2022 
Description : Read VNDLY email and create requirement for P&G client ONLY

-- Changed History -- ======================================================
SrNo		Chnaged Date		Changed By							Purpose to changed  
1			14-06-2022			Sandip Patel						Following below points
2			04-07-2022			Nipul Parikh						Update EmailTo (EmailTo = 'pg@rangam.com')
3			24-08-2022			Sandip Patel						Remove EmailTo from where condition
4			13-09-2022			Sandip Patel						Revert EmailTo (EmailTo = 'pg@rangam.com') into where condition
5			30-09-2022			Sandip Patel						Replace ID 298 insteaded of 255 Client ID (Procter & Gamble)
				1 - Created virtual table to perform the trigger operations (C, U, D)
				2 - Set If conditions to check if the record is inserted or not.
				3 - For duplicate Job Code, added conditions to avoid same entries in the table.
				4 - Update EmailTo condition (EmailTo = 'pg@rangam.com')
6			02-03-2023			Bhavesh/Shailesh					Set Default US country for VNDLY requirements, due to Globalization change.
			Created new variable @CountryID and used in REquirement Master insert query.
7			14-03-2023			Sandip Patel						Ekta has a request to stop auto import functionality for P&G requirement, so i have disabled this trigger. 

*/
ON [dbo].[EmailReceiveFromSvcMaster]
AFTER INSERT
AS
BEGIN
/*
--Update 02-03-2023 Start
--Added by Bhavesh/Shailesh - 02 March 2023
--Reason : Due to Globalization change, we have to set the CountryID for all the requirement, for VNDLY we have set Default Country =1 (US)
--Update 02-03-2023 END
*/
DECLARE @CountryID int =0;
SET @CountryID=1;


IF EXISTS (
	--SELECT EmailReceiveFromSvcID from Inserted WITH (NOLOCK)
	--where EmailFrom like 'noreply@vndly.com' AND EmailTo = 'pg@rangam.com' --And EmailTo = 'timesheets@rangam.com'
	--And EmailSubject like '%New Job Published%'
		SELECT EmailReceiveFromSvcID FROM 
		(
			SELECT
			EmailReceiveFromSvcID, EmailSubject, EmailActualDate, --*,
			ROW_NUMBER() OVER(PARTITION BY EmailSubject ORDER BY EmailReceiveFromSvcID DESC) AS row_number
			--FROM EmailReceiveFromSvcMaster WITH (NOLOCK)
			FROM Inserted WITH (NOLOCK)
			WHERE EmailFrom = 'noreply@vndly.com' AND EmailTo = 'pg@rangam.com' --AND (EmailTo = 'timesheets@rangam.com' OR EmailTo = 'rangamcares@rangam.com')
			--Where EmailFrom='swetarana@rangam.com' -- Added by sweta Temp solution to stop trigger
			AND EmailSubject like '%New Job Published%'
			AND EmailReceiveFromSvcID NOT IN (SELECT EmailReceiveFromSvcID FROM EmailReadHistory WITH (NOLOCK))
		) as tblEmails
			WHERE row_number = 1
			--ORDER BY EmailActualDate DESC
	)

BEGIN
	

	DECLARE @cnt INT = 1, @EmailCnt INT;

	CREATE TABLE #TempEmailID
	(
	 TempEmailRecID INT IDENTITY(1, 1) primary key,
	 TempEmailReceiveFromSvcID INT, 
	 EmailBody 	varchar(max)
	)

	INSERT INTO #TempEmailID (TempEmailReceiveFromSvcID, EmailBody)
	--SELECT EmailReceiveFromSvcID from Inserted WITH (NOLOCK)
	--where EmailFrom like 'noreply@vndly.com' And EmailTo = 'timesheets@rangam.com'
	--And EmailSubject like '%New Job Published%'
	SELECT EmailReceiveFromSvcID, EmailBody FROM 
	(
		SELECT
		EmailReceiveFromSvcID, EmailSubject, EmailActualDate, EmailBody, --*,
		ROW_NUMBER() OVER(PARTITION BY EmailSubject ORDER BY EmailReceiveFromSvcID DESC) AS row_number
		--FROM EmailReceiveFromSvcMaster WITH (NOLOCK)
		FROM Inserted WITH (NOLOCK)
		WHERE EmailFrom = 'noreply@vndly.com' AND EmailTo = 'pg@rangam.com' --AND (EmailTo = 'timesheets@rangam.com' OR EmailTo = 'rangamcares@rangam.com')
		AND EmailSubject like '%New Job Published%'
		AND EmailReceiveFromSvcID NOT IN (SELECT EmailReceiveFromSvcID FROM EmailReadHistory WITH (NOLOCK))
	) as tbl
		WHERE row_number = 1
		--ORDER BY EmailActualDate DESC

	Select @EmailCnt = Count(TempEmailReceiveFromSvcID) from #TempEmailID

	BEGIN TRY
		WHILE @cnt <= @EmailCnt
	
		BEGIN
   
			DECLARE
			@Slots							INT = 3,
			@RequirementCode				VARCHAR(50),
			@ClientID						INT,
			@RequirementStartDate			VARCHAR(100),
			@RequirementEndDate				VARCHAR(100),
			@RequirementOpenDate			DATETIME,
			@RequirementCloseTentativeDate	DATETIME,
			@Status							VARCHAR(20),
			@JobTitle						VARCHAR(100),
			@RequirementJobDescription		VARCHAR(MAX),
			@Address1						VARCHAR(200),
			@Address2						VARCHAR(200),
			@ZIPCode						VARCHAR(8),
			@FLSAClassificationID			INT = 2,
			@VisaID							INT = 14,
			@JobTypeID						INT = 1,
			@ContractTypeID					INT = 1,
			@CategoryID						INT = 7,
			@PositionsOpened				VARCHAR(8),
			@JobTitleID						INT = 0,
			@ZipCodeID						INT = 0,
			@RequirementID					INT = 0,
			@EmailReceiveFromSvcID			INT = 0,
			@AddressID						INT = 0,
			@RCode							INT = 0
			
			SET @RCode  =  (SELECT Top 1 RequirementID + 1 FROM RequirementMaster WITH(NOLOCK)  ORDER BY RequirementID desc ) 
			--------(Select  TOP 1 CAST(REPLACE(RequirementCode,'RCI-PNG-', '')as int) + 1 From RequirementMaster WITH(NOLOCK) Where contains(RequirementCode , '"RCI-PNG-"') order by 1 desc)

			IF EXISTS(Select * from EmailReadHistory WITH (NOLOCK) where EmailReceiveFromSvcID IN (Select TempEmailReceiveFromSvcID FROM #TempEmailID WITH (NOLOCK) WHERE TempEmailRecID = @cnt))
			BEGIN
				PRINT('Record Already Exists in the Table')
			END
			ELSE
			BEGIN

				SELECT 
					@RequirementCode = 'RCI-PNG-'+ CAST(ISNULL(@RCode ,0)as varchar(50))
					,@JobTitle = LTRIM(RTRIM(REPLACE(SUBSTRING(dbo.udf_StripHTML(EmailBody), CHARINDEX('Job Title -', dbo.udf_StripHTML(EmailBody)), CHARINDEX('Number of Positions -', dbo.udf_StripHTML(EmailBody)) - CHARINDEX('Job Title -', dbo.udf_StripHTML(EmailBody))),'Job Title -',''))) 
					,@PositionsOpened = LTRIM(RTRIM(REPLACE(SUBSTRING(dbo.udf_StripHTML(EmailBody), CHARINDEX('Number of Positions -', dbo.udf_StripHTML(EmailBody)), CHARINDEX('Job Location -', dbo.udf_StripHTML(EmailBody)) - CHARINDEX('Number of Positions -', dbo.udf_StripHTML(EmailBody))),'Number of Positions -','')))
					,@Address1 = LTRIM(RTRIM(REPLACE(SUBSTRING(dbo.udf_StripHTML(EmailBody), CHARINDEX('Job Location -', dbo.udf_StripHTML(EmailBody)), CHARINDEX('Job Start Date -', dbo.udf_StripHTML(EmailBody)) - CHARINDEX('Job Location -', dbo.udf_StripHTML(EmailBody))),'Job Location -','')))
					,@RequirementStartDate = LTRIM(RTRIM(REPLACE(SUBSTRING(dbo.udf_StripHTML(EmailBody), CHARINDEX('Job Start Date -', dbo.udf_StripHTML(EmailBody)), CHARINDEX('Job End Date -', dbo.udf_StripHTML(EmailBody)) - CHARINDEX('Job Start Date -', dbo.udf_StripHTML(EmailBody))),'Job Start Date -','')))
					,@RequirementEndDate = LTRIM(RTRIM(REPLACE(SUBSTRING(dbo.udf_StripHTML(EmailBody), CHARINDEX('Job End Date -', dbo.udf_StripHTML(EmailBody)), CHARINDEX('Job Description -', dbo.udf_StripHTML(EmailBody)) - CHARINDEX('Job End Date -', dbo.udf_StripHTML(EmailBody))),'Job End Date -','')))
					,@RequirementJobDescription = LTRIM(RTRIM(REPLACE(SUBSTRING(dbo.udf_StripHTML(EmailBody), CHARINDEX('Job Description -', dbo.udf_StripHTML(EmailBody)), CHARINDEX('Please log in to', dbo.udf_StripHTML(EmailBody)) - CHARINDEX('Job Description -', dbo.udf_StripHTML(EmailBody))),'Job Description -','')))
					,@ZIPCode = LEFT(REVERSE(LEFT(REVERSE(LTRIM(RTRIM(@Address1))), CHARINDEX(' ', REVERSE(LTRIM(RTRIM(@Address1))))-1)), 5)
				FROM #TempEmailID WITH (NOLOCK) 
					WHERE TempEmailRecID = @cnt

				--PRINT try_cast(@RequirementStartDate AS datetime)
				--PRINT try_cast(@RequirementEndDate AS datetime)


				
				Select @EmailReceiveFromSvcID = TempEmailReceiveFromSvcID FROM #TempEmailID WHERE TempEmailRecID = @cnt

				/* Job Title Master */
				IF EXISTS(Select TOP 1 JobTitleID FROM JobTitleMaster JTM WITH (NOLOCK) WHERE JTM.JobTitleText LIKE '%'+ @JobTitle +'%')
					BEGIN
						SELECT TOP 1 @JobTitleID = JobTitleID FROM JobTitleMaster JTM WITH (NOLOCK) WHERE JTM.JobTitleText LIKE '%'+ @JobTitle +'%'	
					END
				ELSE
					BEGIN
						DECLARE @JobTitleIDTable TABLE(JobtitleID INT);
						IF (@JobTitleID = 0)
							BEGIN
								INSERT INTO @JobTitleIDTable
								EXEC [dbo].[Beta_usp_IU_JobTitleMaster]
									0,
									@JobTitle,
									1;
								SET @JobTitleID =
								(
									SELECT TOP 1 ISNULL(JobtitleID, 0)
									FROM @JobTitleIDTable
								);
							END;
					END

				SELECT TOP 1 @ZipCodeID = ZipCodeID FROM ZIPCodeMaster ZM WITH (NOLOCK) WHERE ZM.ZIPCode LIKE '%' + LTRIM(RTRIM(@ZIPCode)) + '%'

				/* Address Master */
				
				DECLARE @ID INT

				EXEC [dbo].[Beta_usp_IU_AddressMaster]
					@Address1,
					NULL,
					@ZIPCode,
					@ZipCodeID,
					0,
					1,
					@ID OUTPUT;
				
				SET @AddressID = @ID

				INSERT INTO RequirementMaster
				(
					RequirementCode,
					JobTitleID,
					ClientID,
					Slots,
					RequirementOpenDate,
					RequirementCloseTentativeDate,
					RequirementJobDescription,
					FLSAClassificationID,
					JobTypeID,
					PositionsOpened,
					CategoryID,
					CreatedBy, 
					CreatedDate,
					CountryID
				)
				VALUES
				(
					@RequirementCode,
					@JobTitleID,
					298, -- Replace ID 298 insteaded of 255 Client ID (Procter & Gamble)
					3, -- Slot
					try_cast(@RequirementStartDate AS datetime),
					try_cast(@RequirementEndDate AS datetime),
					@RequirementJobDescription,
					2, -- FLSAClassificationID
					1, -- Job Type
					1, -- PositionOpened
					7, -- CategoryID
					55, --@CreatedOrModifiedBy,
					GETDATE(),
					@CountryID
				 
				)

				 SELECT @RequirementID = IDENT_CURRENT('RequirementMaster');

				 If (@AddressID > 0)
					 BEGIN
						INSERT INTO RequirementLocation
						 (AddressID, RequirementID, CompanyID)
						 VALUES
						 (@AddressID, @RequirementID, 1)
					 END

				 --Add RequirementVisa 			 
				 EXEC Beta_Usp_IU_RequirementVisa	
				 14
				 ,@RequirementID
				 ,1

				-- Add RequirementStatusTxn 		 
				EXEC Beta_Usp_IU_RequirementStatusTxn 
				1 -- Status ID
				,@RequirementID
				,1
				,NULL
				,1

				Exec Beta_usp_IU_Requirement_ContractTypes  
				@RequirementID
				,1 -- ContractTypeID
				,1 -- CompanyID 

				INSERT INTO EmailReadHistory
				(EmailReceiveFromSvcID, RequirementID, CreatedDate)
				VALUES
				(@EmailReceiveFromSvcID, @RequirementID, GETDATE())

			END
   
			SET @cnt = @cnt + 1;
		END;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH

	DROP TABLE #TempEmailID
	
	END
END
GO
DISABLE TRIGGER [dbo].[Trg_CreateVNDLYRequirementFromClientEmail]
    ON [dbo].[EmailReceiveFromSvcMaster];


GO

