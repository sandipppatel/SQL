--DROP FUNCTION [ApplyMarkupOnRate]
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[UDF_ApplyMarkupOnRate]
--===== Define I/O parameters
(@RequirementID int,@BillRate DECIMAL(8,2)=NULL)
RETURNS decimal(18,2)
AS
     BEGIN

	 declare 
	 @JobTitleID INT=NULL
	,@ClientID INT=NULL
	,@CategoryID INT =NULL	
	,@CompanyID TINYINT=NULL
	,@ContractTypeID Varchar(50)=NULL

	select @JobTitleID=JobTitleID,@ClientID=ClientID,@CategoryID=CategoryID,@CompanyID=CompanyID from RequirementMaster with(nolock) where RequirementID=@RequirementID
	SET @ContractTypeID=STUFF(
                                        (
                                            SELECT ', '+Cast(ContractTypeID as varchar)
                                            FROM RequirementContractTypeTxn WITH (NOLOCK) 
                                           WHERE RequirementID=@RequirementID
                                            FOR XML PATH('')
                                        ), 1, 1, '')

		DECLARE @DiscountPercentage DECIMAL(8,4)
		DECLARE @ActualBillRate DECIMAL(8,2)
		DECLARE @PayRate DECIMAL(8,2)
		DECLARE @MarkupRate DECIMAL(8,2)
		DECLARE @GP DECIMAL(8,2)
		DECLARE @COGS DECIMAL(8,2)
		DECLARE @Margin DECIMAL(8,2)
		DECLARE @ContractTypeMarkupAppliedOn INT=0
		DECLARE @DefaultMargin Decimal(8,2)=0
		DECLARE @MarkupID INT=0
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SET @CompanyID=1
			END
		IF @CompanyID=1
			BEGIN

			SET @ContractTypeMarkupAppliedOn=(SELECT TOP 1 Data FROM Split (@ContractTypeID,',')  AS SP
									LEFT JOIN ClientMarkupMaster CMM ON SP.Data=CMM.MarkupAppliedOnID
									   WHERE MarkupTypeID=1 AND IsActive=1)
   
    	
			SELECT @MarkupID=MarkupID FROM ClientMarkupMaster WITH(NOLOCK) WHERE  ClientID=@clientID AND  MarkupTypeID=3 and MarkupAppliedOnID=@CategoryID 
			
			IF @MarkupID=0
				BEGIN
					SELECT @MarkupID=MarkupID FROM ClientMarkupMaster cmm WITH(NOLOCK) WHERE MarkupTypeID=2 and ClientID=@clientID
						AND MarkupAppliedOnID =@JobTitleID
				END
			IF @MarkupID=0
				BEGIN
					SELECT @MarkupID=MarkupID FROM ClientMarkupMaster cmm WITH(NOLOCK) WHERE MarkupTypeID=1 AND ClientID=@clientID
						AND MarkupAppliedOnID=@ContractTypeMarkupAppliedOn
				END
			
			IF @MarkupID=0
				BEGIN
					SELECT @MarkupID=MarkupID FROM ClientMarkupMaster cmm WITH(NOLOCK) WHERE MarkupTypeID=4 and ClientID=@clientID
						AND ((@BillRate > 0 AND cmm.ConditionID = 1 AND @BillRate < cmm.BillRateMin)
						  OR 
						  (@BillRate > 0 AND cmm.ConditionID = 3 AND @BillRate > cmm.BillRateMin)
						  OR
						   (@BillRate > 0 AND cmm.ConditionID = 2 AND @BillRate between cmm.BillRateMin and cmm.BillRateMax)
						)
				END
			 IF @MarkupID=0
				BEGIN
					SELECT @MarkupID=MarkupID FROM ClientMarkupMaster cmm WITH(NOLOCK) 
						WHERE ClientID=@clientID 
						AND MarkupTypeID=5 
						AND MarkupAppliedOnID =0
				END
			
			
			
			SELECT @MarkupRate=ISNULL(cmm.MarkupAmount,0) FROM ClientMarkupMaster cmm WITH(NOLOCK) WHERE MarkupID=@MarkupID
			 
			 --SET @MarkupRate = (Select TOP 1 ISNULL(cmm.MarkupAmount,0) from ClientMarkupMaster cmm WITH(NOLOCK)
			 --WHERE ClientID=@ClientID  
				--  AND IsActive=1
				--    AND  
				--    (( 
				--	   (@BillRate > 0 AND cmm.ConditionID = 1 AND @BillRate < cmm.BillRateMin)
				--		  OR 
				--		  (@BillRate > 0 AND cmm.ConditionID = 3 AND @BillRate > cmm.BillRateMin)
				--		  OR
				--		   (@BillRate > 0 AND cmm.ConditionID = 2 AND @BillRate between cmm.BillRateMin and cmm.BillRateMax)
				--		   AND MarkupTypeID = 4 
				--	   )
				--    OR ((@CategoryID  >  0  AND MarkupTypeID=3 AND MarkupAppliedOnID =@CategoryID)
				--    AND (  
				--	   (@BillRate > 0 AND cmm.ConditionID = 1 AND @BillRate < cmm.BillRateMin)
				--		  OR 
				--		  (@BillRate > 0 AND cmm.ConditionID = 3 AND @BillRate > cmm.BillRateMin)
				--		  OR
				--		   (@BillRate > 0 AND cmm.ConditionID = 2 AND @BillRate between cmm.BillRateMin and cmm.BillRateMax)
	    
				--	   ))

				--     OR ((@CategoryID  >  0  AND MarkupTypeID=3 AND MarkupAppliedOnID =@CategoryID))
				--    OR ((@JobTitleID  >  0  AND MarkupTypeID=2 AND MarkupAppliedOnID =@JobTitleID)
				--    AND (  
				--	   (@BillRate > 0 AND cmm.ConditionID = 1 AND @BillRate < cmm.BillRateMin)
				--		  OR 
				--		  (@BillRate > 0 AND cmm.ConditionID = 3 AND @BillRate > cmm.BillRateMin)
				--		  OR
				--		   (@BillRate > 0 AND cmm.ConditionID = 2 AND @BillRate between cmm.BillRateMin and cmm.BillRateMax)
	    
				--	   ))
				--    OR ((@JobTitleID  >  0  AND MarkupTypeID=2 AND MarkupAppliedOnID =@JobTitleID))
				--    OR (((@ContractTypeID <> ''OR @ContractTypeID IS NOT NULL)  AND MarkupTypeID=1 AND MarkupAppliedOnID=@ContractTypeMarkupAppliedOn))
				--    ))


			IF(@MarkupRate IS NULL)
			    BEGIN 
					 SET @MarkupRate=(Select TOP 1 ISNULL(cmm.MarkupAmount,0) from ClientMarkupMaster cmm WITH(NOLOCK)
							     WHERE ClientID=@ClientID  
								AND IsActive=1
								AND MarkupTypeID=5)
			    END

			IF(@MarkupRate IS NOT NULL)
			    BEGIN  
				   SET @COGS=@BillRate/(1+(@MarkupRate/100))
				   SET @GP=@BillRate-@COGS
				   SET @Margin=(@GP/@BillRate)*100
				   SET @PayRate=@BillRate * ((100-@Margin)/100)
			    END	 
			ELSE
			    BEGIN
				   SET @PayRate=@BillRate * 0.70
			    END
			END
		ELSE 
			BEGIN
				SET @PayRate=@BillRate * 0.50
			END

		SELECT @DiscountPercentage=SUM(DiscountPercentage)
			FROM ClientDiscount WITH (NOLOCK)
				WHERE ClientID = @ClientID
				AND  DiscountTypeID =4;

		IF(@DiscountPercentage IS NOT NULL)
			BEGIN
				IF @DiscountPercentage>1 
					BEGIN
						SET @DiscountPercentage=convert(DECIMAL(4,4),(@DiscountPercentage/100))
					END
			END 

		 IF(@CompanyID =1)
			BEGIN
				SET @DefaultMargin=0.70
			END
		 ELSE
			 BEGIN
				SET @DefaultMargin=0.50
			 END

		SET @ActualBillRate=@BillRate * (1 -  CASE WHEN @DiscountPercentage<1 THEN ISNULL(@DiscountPercentage,0) ELSE 0 END)
		
		RETURN @ActualBillRate;
	END;

GO

