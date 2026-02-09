CREATE FUNCTION [dbo].[MarkupRateForClient]
--===============================================
--Update History :-
------------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1                            13-Sept-2023					  Kruti tur                     Edited bill rate ,pay rate size - 9910
-----------------------------------------------------------------------------------------------------

--===== Define I/O parameters
(@JobTitleID INT=NULL
,@ClientID INT=NULL
,@CategoryID INT =NULL
,@BillRate DECIMAL(9,2)=NULL
,@CompanyID TINYINT=NULL
,@ContractTypeID Varchar(50)=NULL)
RETURNS @MarkupData TABLE
(PayRate       DECIMAL(9,2),
 ActualBillRate DECIMAL(9,2),
 MarkupRate DECIMAL(9,2),
 Margin  DECIMAL(9,2),
 MinPayRate DECIMAL(9,2),
 MaxPayRate DECIMAL(9,2)
)
AS
     BEGIN

		DECLARE @DiscountPercentage DECIMAL(9,4)
		DECLARE @ActualBillRate DECIMAL(9,2)
		DECLARE @PayRate DECIMAL(9,2)
		DECLARE @MarkupRate DECIMAL(9,2)
		DECLARE @GP DECIMAL(9,2)
		DECLARE @COGS DECIMAL(9,2)
		DECLARE @Margin DECIMAL(9,2)
		DECLARE @ContractTypeMarkupAppliedOn INT=0
		DECLARE @DefaultMargin Decimal(9,2)=0
		DECLARE @MinPayRate DECIMAL(9,2)
		DECLARE @MaxPayRate DECIMAL(9,2)
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SET @CompanyID=1
			END
		IF @CompanyID=1
			BEGIN

			SET @ContractTypeMarkupAppliedOn=(SELECT TOP 1 Data FROM Split (@ContractTypeID,',')  AS SP
									LEFT JOIN ClientMarkupMaster CMM WITH(NOLOCK) ON SP.Data=CMM.MarkupAppliedOnID
									   WHERE MarkupTypeID=1 AND IsActive=1)
   
    

			 SET @MarkupRate = (Select TOP 1 ISNULL(cmm.MarkupAmount,0) from ClientMarkupMaster cmm WITH(NOLOCK)
			 WHERE ClientID=@ClientID  
				  AND IsActive=1
				    AND  
				    (( 
					   (@BillRate > 0 AND cmm.ConditionID = 1 AND @BillRate < cmm.BillRateMin)
						  OR 
						  (@BillRate > 0 AND cmm.ConditionID = 3 AND @BillRate > cmm.BillRateMin)
						  OR
						   (@BillRate > 0 AND cmm.ConditionID = 2 AND @BillRate between cmm.BillRateMin and cmm.BillRateMax)
						   AND MarkupTypeID = 4 
					   )
				    OR ((@CategoryID  >  0  AND MarkupTypeID=3 AND MarkupAppliedOnID =@CategoryID)
				    AND (  
					   (@BillRate > 0 AND cmm.ConditionID = 1 AND @BillRate < cmm.BillRateMin)
						  OR 
						  (@BillRate > 0 AND cmm.ConditionID = 3 AND @BillRate > cmm.BillRateMin)
						  OR
						   (@BillRate > 0 AND cmm.ConditionID = 2 AND @BillRate between cmm.BillRateMin and cmm.BillRateMax)
	    
					   ))

				     OR ((@CategoryID  >  0  AND MarkupTypeID=3 AND MarkupAppliedOnID =@CategoryID))
				    OR ((@JobTitleID  >  0  AND MarkupTypeID=2 AND MarkupAppliedOnID =@JobTitleID)
				    AND (  
					   (@BillRate > 0 AND cmm.ConditionID = 1 AND @BillRate < cmm.BillRateMin)
						  OR 
						  (@BillRate > 0 AND cmm.ConditionID = 3 AND @BillRate > cmm.BillRateMin)
						  OR
						   (@BillRate > 0 AND cmm.ConditionID = 2 AND @BillRate between cmm.BillRateMin and cmm.BillRateMax)
	    
					   ))
				    OR ((@JobTitleID  >  0  AND MarkupTypeID=2 AND MarkupAppliedOnID =@JobTitleID))
				    OR (((@ContractTypeID <> ''OR @ContractTypeID IS NOT NULL)  AND MarkupTypeID=1 AND MarkupAppliedOnID=@ContractTypeMarkupAppliedOn))
				    --OR (MarkupTypeID=5)
				    ))


				IF(@MarkupRate IS NULL)
				    BEGIN 
					 SET @MarkupRate=ISNULL((Select TOP 1 ISNULL(cmm.MarkupAmount,55) from ClientMarkupMaster cmm WITH(NOLOCK) --SET Default MarkUp rate 55 when mark up rate for Client not Exist on 27 Feb 2023
								     WHERE ClientID=@ClientID  
									AND IsActive=1
									AND MarkupTypeID=5),55)
				    END

				IF(@MarkupRate IS NOT NULL)
				    BEGIN  
					   SET @COGS=@BillRate/(1+(@MarkupRate/100))
					   SET @GP=@BillRate-@COGS
					   SET @Margin=(@GP/@BillRate)*100
					   SET @PayRate=@BillRate * ((100-@Margin)/100)					   
					   SET @MaxPayRate=@BillRate * ((100-@Margin)/100)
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
				WHERE ClientID = @ClientID;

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

		SET @ActualBillRate=@BillRate * (1 - ISNULL(@DiscountPercentage,0))
		SET @MinPayRate= (@ActualBillRate - ((@ActualBillRate - 6)/100))/(1+(@MarkupRate/100))
				

		INSERT INTO @MarkupData
		SELECT @PayRate as PayRate,@ActualBillRate  as ActualBillRate,@MarkupRate as  MarkupRate, ISNULL(@Margin,@DefaultMargin) as Margin,@MinPayRate as MinPayRate,@MaxPayRate as MaxPayRate

	   RETURN;

	END;

GO

