

CREATE PROCEDURE [Beta_usp_IU_RequestTypeControl]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Insert or update RequestTypeControl for individual 
-- Parameters	: Exec [Usp_IU_RequestTypeControl] 1,N'Assessment',N'Assessment',1
-- =============================================
@RequestTypeControlID                                  INT           = 0,
@Label                               NVARCHAR(MAX) = NULL,
@Type                                VARCHAR(50)   = NULL,
@IsActive                            BIT           = 0,
@IsRequired                          BIT           = 0,
@DefaultValue                        NVARCHAR(100) = NULL,
@DataKey                             NVARCHAR(100) = NULL,
@ControlValidationRuleID             INT      = 0,
@CreatedBy                           INT           = 0,
@Tooltip                             NVARCHAR(MAX) = NULL,
@MinLength                           INT      = 0,
@MaxLength                           INT      = 0,
@SortOrder                           INT      = 0,
@OnboardingCheckListAddFieldOptionID INT           = 0,
@RequestMasterListID                 INT           = NULL,
@OnboardingCheckListID                   INT           = 0
,@CompanyID tinyint=1
,@OnboardingCommonchecklistHeadingID int=0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
		 IF @RequestMasterListID=0
			BEGIN
				SET @RequestMasterListID=NULL
			END
		IF @ControlValidationRuleID=0
			BEGIN
				SET @ControlValidationRuleID=NULL
			END
         -- Insert statements for procedure here
         BEGIN TRY
             IF(@Label IS NOT NULL AND LEN(@Label)>0)
			     BEGIN
                     IF EXISTS(SELECT RequestTypeControlID FROM [RequestTypeControl] WITH(NOLOCK) WHERE Label = @Label AND OnboardingCheckListID = @OnboardingCheckListID AND CompanyID=@CompanyID)
                         BEGIN
                             SELECT 2;
                         END;
                     ELSE
                         BEGIN
							 IF NOT EXISTS(SELECT 1 FROM RequestTypeControl WITH(NOLOCK) WHERE Label = @Label AND OnboardingCheckListID = @OnboardingCheckListID AND CompanyID=@CompanyID)
                                 BEGIN
									 INSERT INTO [RequestTypeControl]
                                     (RequestMasterListID
										,OnboardingCheckListAddFieldOptionID
										,OnboardingCheckListID
										,Label
										,[Type]
										,IsRequired
										,DefaultValue
										,DataKey
										,IsActive
										,ControlValidationRuleID
										,CreatedBy
										,CreatedOn
										,Tooltip
										,MinLength
										,[MaxLength]
										,SortOrder
										,CompanyID
										,OnboardingCommonChecklistHeadingNameMasterID
                                     )
                                     VALUES
                                     (	@RequestMasterListID
										,@OnboardingCheckListAddFieldOptionID
										,@OnboardingCheckListID
										,@Label
										,@Type
										,@IsRequired
										,@DefaultValue
										,@DataKey
										,@IsActive
										,@ControlValidationRuleID
										,@CreatedBy
										,GETDATE()										
										,@Tooltip
										,@MinLength
										,@MaxLength
										,@SortOrder
										,@CompanyID
										,@OnboardingCommonchecklistHeadingID
                                     );

									 DECLARE @RID INT=0
									 SET @RID= IDENT_CURRENT('RequestTypeControl')

									 DECLARE @CurrentPosition int
									DECLARE @direction int
									DECLARE @MaxPos int

									SELECT @CurrentPosition=SortOrder FROM [RequestTypeControl] WITH(NOLOCK) 
									WHERE CompanyID=@CompanyID AND RequestTypeControlID=@RID AND OnboardingCheckListID=@OnboardingCheckListID

									SELECT @direction =CASE WHEN  @SortOrder > @CurrentPosition THEN 2 ELSE 1 END;
			
									SELECT @MaxPos=MAX(SortOrder) FROM [RequestTypeControl] WITH(NOLOCK) WHERE CompanyID=@CompanyID 
									AND OnboardingCheckListID=@OnboardingCheckListID
					
									UPDATE [RequestTypeControl] SET 
										SortOrder = 0   
										WHERE  SortOrder = @CurrentPosition  AND CompanyID=@CompanyID AND RequestTypeControlID=@RID
										AND OnboardingCheckListID=@OnboardingCheckListID

									IF(@direction=1)--up
										BEGIN
											UPDATE [RequestTypeControl]  SET    SortOrder = ( SortOrder + 1 )   
												WHERE  SortOrder >= @SortOrder   
												AND SortOrder <= @CurrentPosition   
												AND OnboardingCheckListID=@OnboardingCheckListID
										END
									ELSE IF(@direction=2)--down
										BEGIN
											UPDATE  [RequestTypeControl]  SET    SortOrder = ( SortOrder - 1 )   
											WHERE  SortOrder > @CurrentPosition   
											AND SortOrder <= @SortOrder
											AND OnboardingCheckListID=@OnboardingCheckListID  					
										END
									IF(@MaxPos<@SortOrder)
										BEGIN
											SET @SortOrder=@MaxPos
										END
									--IF(@MaxPos<@DisplayOrder)
									--	BEGIN
									--		SET @DisplayOrder=@MaxPos
									--	END
									UPDATE [RequestTypeControl] SET SortOrder = @SortOrder  
									WHERE  CompanyID=@CompanyID AND  RequestTypeControlID=@RID AND SortOrder=0
									AND OnboardingCheckListID=@OnboardingCheckListID


                                 END;
                             SELECT 1;
                         END;
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 0;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

