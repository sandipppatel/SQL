


-- =============================================
-- Author:		Sandip Patel
-- Create date: 04-11-2015
-- Description: Insert/update RequirementMaster
-- Parameters	:	
/*	EXEC	 [dbo].[Usp_IU_RequirementMaster]
			@RequirementID = 28319,
			@RequirementCode = N'RCI-NT-TEST',
			@JobTitleID = 15,
			@JobTypeID = 1,
			@ClientID = 161,
			@CategoryID = 5,
			@PositionsOpened = 4,
			@Slots = 3,
			@RequirementOpenDate = N'2015-10-15 00:00:00.000',
			@RequirementCloseTentativeDate = N'2015-10-31 00:00:00.000',
			@RequirementDuration = N'6 months',
			@RequirementJobDescription = N'<p>NET</p>',
			@ActualRequirement = NULL,
			@IsClientUpdated = 0,
			@IsDeleted = 0,
			@IsRequirementOpenDateASAP = 1
*/

-- =============================================
CREATE PROCEDURE [Usp_IU_RequirementMaster]
	-- Add the parameters for the stored procedure here		
	@RequirementID int = 0,
	@RequirementCode varchar(150) = NULL,
	@ClientJobCode varchar(100) = NULL,
	@JobTitleID int = 0 ,
	@JobTypeID int = 0 ,
	@ClientID int = 0 ,
	@CategoryID int = 0 ,
	@PositionsOpened int = 0 ,
	@Slots int = 0 ,
	@RequirementOpenDate datetime = NULL,
	@RequirementCloseTentativeDate datetime = NULL,
	@RequirementDuration varchar(120) = NULL,
	@RequirementJobDescription varchar(max) = NULL,
	@ActualRequirement varchar(max) = NULL,
	@IsClientUpdated bit = NULL,
	@IsDeleted bit = NULL,
	@IsRequirementOpenDateASAP bit = NULL,
	@CreatedOrModifiedBy int
	,@SubjectLine VARCHAR(255)=NULL 
	,@DueDate DATETIME =null
	,@IsRAR BIT = 0
	,@IsVetsRequirement BIT = 0
	,@FLSAClassificationID int = 0
	,@IsUnescortedNuclearAccess BIT=NULL
	,@IsExportControlRequirement BIT=NULL
	,@IsHeroBridgeRequirement BIT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	Declare @Cnt int=0, @ID int 
	Declare @isJobTitle bit = 0,@isJobType bit = 0, @isClient bit = 0, @isCategory bit = 0 
	 
	IF exists (Select 1 from JobTitleMaster Where JobTitleID = @JobTitleID)
	Begin
		set @isJobTitle = 1
	End
	
	IF exists (Select 1 from JobTypeMaster Where JobTypeID = @JobTypeID)
	Begin
		set @isJobType = 1
	End
	
	IF exists (Select 1 from ClientMaster Where ClientID = @ClientID)
	Begin
		set @isClient = 1
	End
	
	IF exists (Select 1 from CategoryMaster Where CategoryID = @CategoryID)
	Begin
		set @isCategory = 1
	End
	
	IF @isJobTitle = 1 and @isJobType = 1 and @isClient = 1 and @isCategory = 1 
	BEGIN
		if Exists (select 1 from RequirementMaster with (nolock) where RequirementID = @RequirementID)
		BEGIN
			IF(@DueDate is not null)
				BEGIN
					IF(SELECT DATEDIFF(MINUTE,rm.DueDate,@DueDate) FROM RequirementMaster RM WITH (NOLOCK) WHERE 
						rm.RequirementID=@RequirementID)>0
						BEGIN
							IF Exists (SELECT 1 FROM ClientMaster WHERE ClientName like '%DOITT-ITCS4%' AND ClientID = @ClientID ) --only for ITCS4
								BEGIN
									EXEC usp_IU_ClientPartnerEmail @RequirementID=@RequirementID
								END
						END
				END
			
			UPDATE  RequirementMaster
			  SET RequirementCode=@RequirementCode,
				  ClientJobCode=@ClientJobCode,
				  JobTitleID = @JobTitleID,				
				  JobTypeID = @JobTypeID,				
				  ClientID = @ClientID,					
				  CategoryID = @CategoryID,				
				  PositionsOpened = @PositionsOpened,	
				  Slots = @Slots,						
				  RequirementOpenDate = @RequirementOpenDate,	
				  RequirementCloseTentativeDate = @RequirementCloseTentativeDate,	
				  RequirementDuration = @RequirementDuration, 
				  RequirementJobDescription = @RequirementJobDescription,
				 -- ActualRequirement = @ActualRequirement, 
				  IsClientUpdated = @IsClientUpdated, 
				  IsDeleted = @IsDeleted, 
				  IsRequirementOpenDateASAP = @IsRequirementOpenDateASAP,
				  ModifiedBy = @CreatedOrModifiedBy,
				  ModifiedDate = getdate()
				  ,SubjectLine = @SubjectLine
				  ,DueDate = @DueDate
				  ,IsRAR = @IsRAR
				  ,IsVetsRequirement = @IsVetsRequirement
				  ,FLSAClassificationID = @FLSAClassificationID
				  ,IsUnescortedNuclearAccess=@IsUnescortedNuclearAccess
				  ,IsExportControlRequirement=@IsExportControlRequirement
				  ,IsHeroBridgeRequirement = @IsHeroBridgeRequirement
			 WHERE  RequirementID = @RequirementID
			 
			Set @ID = @RequirementID
		END
		ELSE
		BEGIN
			
			--RequirementID	RequirementCode	JobTitleID	JobTypeID	ClientID	CategoryID	PositionsOpened	Slots	RequirementOpenDate	RequirementCloseTentativeDate	RequirementDuration	RequirementJobDescription	ActualRequirement	IsClientUpdated	IsDeleted	IsRequirementOpenDateASAP	
			--		28392	RCI-TEST-004	16	2	1	4	0	2	NULL	NULL	NULL	NULL	NULL	0	0	0	1078	2016-01-04 00:36:49.917	1078	2016-01-04 00:36:49.917
		
			INSERT INTO RequirementMaster
			   (
			   RequirementCode
			   ,ClientJobCode
			   ,JobTitleID
			   ,JobTypeID
			   ,ClientID
			   ,CategoryID
			   ,PositionsOpened
			   ,Slots
			   ,RequirementOpenDate
			   ,RequirementCloseTentativeDate
			   ,RequirementDuration
			   ,RequirementJobDescription
			   ,ActualRequirement
			   ,IsClientUpdated
			   ,IsDeleted
			   ,IsRequirementOpenDateASAP
			   ,CreatedBy
			   ,CreatedDate
			   ,SubjectLine
			   ,DueDate
			   ,IsRAR
			   ,IsVetsRequirement
			   ,FLSAClassificationID
			   ,IsUnescortedNuclearAccess
			   ,IsExportControlRequirement
			   ,IsHeroBridgeRequirement
			   )
		 VALUES
			   (
			   @RequirementCode,
			   @ClientJobCode,
			   @JobTitleID,  
			   @JobTypeID,  
			   @ClientID, 
			   @CategoryID, 
			   @PositionsOpened,  
			   @Slots, 
			   @RequirementOpenDate,  
			   @RequirementCloseTentativeDate,  
			   @RequirementDuration, 
			   @RequirementJobDescription, 
			   @ActualRequirement,  
			   @IsClientUpdated,  
			   @IsDeleted, 
			   @IsRequirementOpenDateASAP,
			   @CreatedOrModifiedBy,
			   GetDate()
			   ,@SubjectLine
			   ,@DueDate
			   ,@IsRAR
			   ,@IsVetsRequirement
			   ,@FLSAClassificationID
			   ,@IsUnescortedNuclearAccess
			   ,@IsExportControlRequirement
			   ,@IsHeroBridgeRequirement
			   )
		
			Select  @ID = IDENT_CURRENT('RequirementMaster') 

			IF EXISTS
                     (
                         SELECT 1
                         FROM ClientMaster CM WITH (NOLOCK)
                              INNER JOIN RequirementMaster RM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
						LEFT JOIN ClientPartnerEmail CPE WITH (NOLOCK) ON CPE.RequirementID = RM.RequirementID
                         WHERE CM.ClientID = 201 AND RM.RequirementID = @ID AND CPE.RequirementID IS NULL
                     ) --only for ITCS4
                         BEGIN
                              EXEC usp_IU_ClientPartnerEmail
                                  @RequirementID = @ID;
                         END;
			 
		END
		
	END 
	
	Return  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

