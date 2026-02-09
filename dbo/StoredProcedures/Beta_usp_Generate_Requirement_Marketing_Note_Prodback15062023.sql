


CREATE PROCEDURE [Beta_usp_Generate_Requirement_Marketing_Note_Prodback15062023]
--=================================================================
		--Author		:	Haresh Kyada
		--Created ON.	:	10/10/2017
		--Parameter		:	exec [Beta_usp_Generate_Requirement_Marketing_Note] @CompanyID=1,@ViewID=35,@RequirementID = 46103,@SkillSet =NULL

		-- Modified By Sweta rana 
		-- Job code -- For Motorola i.e ClientID=217 Jobcode= RequirementCode(Jobcode not Client JobCode)
--=================================================================
@CompanyID TINYINT=0
,@ViewID INT=0
,@RequirementID INT = NULL
,@SkillSet VARCHAR(50)=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @ClientID INT=0
		DECLARE @IsSkillSetExist BIT=0
		DECLARE @IsJobTitleStartChar BIT=0
		DECLARE @MandatorySkills VARCHAR(max)=NULL
		DECLARE @RelatedSkills VARCHAR(2000)=NULL
		DECLARE @MarketingNote VARCHAR(MAX)=NULL
		
		DECLARE @ClientName VARCHAR(200),
		@JobTitle VARCHAR(200),
		@JobCode VARCHAR(100),
		@JobLocation VARCHAR(100),
		@Duration VARCHAR(20),
		@StartDate VARCHAR(20),
		@JobDescription VARCHAR(MAX),
		@RequirementSkill VARCHAR(50),
		@OtherLocation VARCHAR(500),
		@CityName VARCHAR(100),
		@StateShortCode VARCHAR(20),
		@IsRemoteLocation BIT,
		@PayRate varchar(500), 
		@RateType varchar(500),
		@MinPayRate varchar(500),
		@MaxPayRate varchar(500)
		


		SELECT @ClientID=ClientID 
			,@IsSkillSetExist=CASE WHEN CHARINDEX(@SkillSet, RequirementJobDescription)>0 THEN 1 ELSE 0 END		
			,@IsJobTitleStartChar=CASE WHEN @ViewID=47 AND JTM.JobTitleText LIKE '[aeiou]%' THEN 1 ELSE 0 END
			,@MandatorySkills =dbo.Beta_Requirement_Skill_For_Marketing(RM.RequirementID,@ViewID)
		FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
				ON JTM.JobTitleID=RM.JobTitleID
			WHERE  RM.CompanyID=@CompanyID AND RequirementID=@RequirementID
		
		--CHECK CLIENT ID IS VERIZON CLIENT
		IF @SkillSet IS NOT NULL AND @SkillSet<>''
			BEGIN
				IF @ClientID IN(146, 147, 148, 175, 176, 179, 181, 182, 183, 193, 194)
					BEGIN
						IF @IsSkillSetExist =1
							BEGIN
								SELECT @RelatedSkills=dbo.Beta_Requirement_RelatedSkill_For_Marketing(RM.RequirementID,@SkillSet)
								FROM RequirementMaster RM WITH(NOLOCK)
									WHERE  RM.CompanyID=@CompanyID AND RequirementID=@RequirementID
							END
					END
			END
			

			SELECT @MarketingNote=ViewContent
		    FROM ViewMaster WITH(NOLOCK) WHERE ViewID=@ViewID AND CompanyID=@CompanyID
			
			-- Mandatory Skills
			--SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills#',@MandatorySkills)
			--SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills1#',@MandatorySkills)
			
			-- Related Skills 
			IF(@RelatedSkills IS NOT NULL AND @RelatedSkills<>'')
				BEGIN
					SET @MarketingNote=Replace(@MarketingNote,'#RelatedSkillsTitle#', 'Related Skills');
					SET @MarketingNote=REPLACE(@MarketingNote,'#RelatedSkills#',isnull(@RelatedSkills,''))
				END
			ELSE
				BEGIN
					SET @MarketingNote=Replace(@MarketingNote,'#RelatedSkillsTitle#', '');
					SET @MarketingNote=REPLACE(@MarketingNote,'#RelatedSkills#','')
				END
			
	        
			--@OtherLocation
			SELECT 
			   @OtherLocation=STUFF((select ' or ' + AM.BaseAddress from RequirementOtherLocation rl WITH (NOLOCK) 
					LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID
					WHERE rl.CompanyID=@CompanyID
						AND rl.RequirementID = _out.RequirementID
					  FOR XML PATH('')), 1, 1, '')
			FROM RequirementOtherLocation _out WITH (NOLOCK) 
			WHERE _out.CompanyID=@CompanyID 
						AND _out.RequirementID = @RequirementID
			GROUP BY _out.RequirementID

		
		SELECT @JobCode=CASE WHEN @ClientID=217 THEN rm.RequirementCode ELSE (CASE WHEN RM.ClientJobCode IS NOT NULL THEN RM.ClientJobCode ELSE rm.RequirementCode END) END
			,@StartDate=CASE 
				WHEN rm.RequirementOpenDate IS NULL
					THEN ''
				ELSE convert(VARCHAR(12), rm.RequirementOpenDate, 101)
				END
			
			,@Duration=rm.RequirementDuration
			,@ClientName=cm.ClientName
			,@JobTitle=CASE WHEN @ViewID=47 THEN 
					CASE WHEN @IsJobTitleStartChar=1 THEN 
							'an ' + jtm.JobTitleText 
						ELSE 
							'a '+ jtm.JobTitleText 
						END
					ELSE 
						JTM.JobTitleText
					END
			--,@PayRate = CONCAT(rr.MinPayRate,' - ',rr.MaxPayRate) -- added by kruti 
			,@JobDescription=rm.RequirementJobDescription
			,@RequirementSkill=rs.MandatorySkill1
			,@JobLocation=CASE WHEN ISNULL(RM.IsRemoteLocation,0)=1 THEN 'Remote' ELSE AM.BaseAddress	END
			,@CityName=AM.CityName
			,@StateShortCode=AM.StateShortName
			,@IsRemoteLocation=ISNULL(RM.IsRemoteLocation,0)
			,@MinPayRate = ISNULL(rr.MinPayRate,0) -- added by kruti 
			,@MaxPayRate = ISNULL(rr.MaxPayRate,0) -- added by kruti 
			,@RateType = ISNULL(pr.PayRateTypeText,'NA') -- added by kruti 
		FROM RequirementMaster rm WITH (NOLOCK)
			INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
			INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID
			LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
			LEFT JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID
			LEFT OUTER JOIN RequirementSkill rs WITH (NOLOCK) ON rs.RequirementID = rm.RequirementID
			left join RequirementRate rr WITH (NOLOCK) on rr.RequirementID = rm.RequirementID -- added by kruti
			left join PayRateTypeMaster pr WITH (NOLOCK) on pr.PayRateTypeID = rr.PayRateTypeID -- added by kruti
		WHERE RM.CompanyID=@CompanyID 
			AND rm.RequirementID = @RequirementID
		
		SET @MarketingNote=REPLACE(@MarketingNote,'#MinPayRate#', @MinPayRate); -- added by kruti 
		SET @MarketingNote=REPLACE(@MarketingNote,'#MaxPayRate#', @MaxPayRate); -- added by kruti 
		SET @MarketingNote=REPLACE(@MarketingNote,'#PayRateType#', @RateType); -- added by kruti 
		SET @MarketingNote=Replace(@MarketingNote,'#RequirementID#', ltrim(rtrim(str(@RequirementID))));
		SET @MarketingNote=REPLACE(@MarketingNote,'#ClientName#', ISNULL(@ClientName,''));
		
		SET @MarketingNote=REPLACE(@MarketingNote,'#JobTitle#', ISNULL(@JobTitle,''));

		IF(@CityName IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#CityName#', @CityName);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#CityName#', '');

		IF(@StateShortCode IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#StateShortCode#', @StateShortCode);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#StateShortCode#', '');

		
		IF(@JobCode IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#JobCode#', @JobCode);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#JobCode#', '');
		

		IF(@JobLocation IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#JobLocation#',CASE WHEN @IsRemoteLocation=1 THEN 'Remote' ELSE  @JobLocation END);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#JobLocation#', '');
		
	

		IF(@Duration IS NOT NULL)
			IF ISNUMERIC(@Duration)=1
				BEGIN
					SET @MarketingNote=REPLACE(@MarketingNote,'#Duration#', @Duration + ' Months');
				END
			ELSE
				BEGIN
					SET @MarketingNote=REPLACE(@MarketingNote,'#Duration#', @Duration);
				END
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#Duration#', '');

		IF(@StartDate IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#StartDate#', @StartDate);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#StartDate#', '');

				

		IF(@JobDescription IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#JobDescription#', @JobDescription);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#JobDescription#', '');
		--Skills
		IF(@MandatorySkills IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills#', @MandatorySkills);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills#', '');
		
		IF(@MandatorySkills IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills1#', @MandatorySkills);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills1#', '');
		
		IF(@RequirementSkill IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#RequirementSkill#', @RequirementSkill);
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#RequirementSkill#', '');
		
		IF(@OtherLocation IS NOT NULL)
			SET @MarketingNote=REPLACE(@MarketingNote,'#OtherLocation#', ISNULL(@OtherLocation,''));
		ELSE
			SET @MarketingNote=REPLACE(@MarketingNote,'#OtherLocation#', '');
		
		SELECT @MarketingNote AS Notes
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

